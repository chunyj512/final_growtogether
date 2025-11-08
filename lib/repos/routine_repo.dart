import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/palette.dart';

/// 루틴 추천 데이터를 Firestore에서 읽어오는 Repository
class RoutineRepo {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// 특정 날짜의 루틴 추천 데이터 가져오기
  /// 
  /// 입력:
  /// - childId: 아이 ID
  /// - date: 날짜 (YYYY-MM-DD 형식)
  /// 
  /// 출력:
  /// - Map<String, dynamic>? (없으면 null)
  ///   - recId: 추천 ID
  ///   - items: List<Map> (time, activity, tip)
  Future<Map<String, dynamic>?> getRoutineRecommendation({
    required String childId,
    required String date,
  }) async {
    try {
      final recId = '${date}_$childId';
      final doc = await _db.collection('routine_recommendations').doc(recId).get();
      
      if (!doc.exists) {
        print('⚠️ [RoutineRepo] 루틴 추천 데이터 없음: $recId');
        return null;
      }

      final data = doc.data();
      print('✅ [RoutineRepo] 루틴 추천 데이터 로드: $recId, items=${data?['items']?.length ?? 0}개');
      print('📦 [RoutineRepo] selectedPackages: ${data?['selectedPackages']}');
      print('📦 [RoutineRepo] appliedPackages: ${data?['appliedPackages']}');
      print('📦 [RoutineRepo] 전체 데이터 키: ${data?.keys.toList()}');
      
      return data;
    } catch (e) {
      print('❌ [RoutineRepo] 에러: $e');
      rethrow;
    }
  }

  /// children 문서에서 직접 읽기 (fallback용)
  /// 배우자 연동 시 sharedChildId를 사용하지만, children 문서는 개별 uid로 저장됨
  /// 따라서 sharedChildId가 있으면 해당 문서를 사용, 없으면 childId 문서 사용
  /// 마이그레이션 후에는 sharedChildId 문서에 모든 정보가 있으므로 우선 사용
  Future<Map<String, dynamic>?> getChildDocument(String childId) async {
    try {
      // 먼저 childId로 시도 (sharedChildId인 경우, 마이그레이션 후 모든 정보가 여기 있음)
      var doc = await _db.collection('children').doc(childId).get();
      if (doc.exists) {
        return doc.data();
      }
      
      // 없으면 현재 사용자의 uid로 시도 (fallback - 마이그레이션 전 데이터)
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && childId != user.uid) {
        doc = await _db.collection('children').doc(user.uid).get();
        if (doc.exists) {
          return doc.data();
        }
      }
      
      // 마지막으로 childId가 다른 사용자의 uid일 수 있으므로 (배우자 연동 시)
      // childId 자체가 다른 사용자의 uid인 경우도 시도
      if (user != null && childId != user.uid) {
        // 이미 위에서 시도했으므로 여기서는 null 반환
      }
      
      return null;
    } catch (e) {
      print('❌ [RoutineRepo] children 문서 읽기 실패: $e');
      return null;
    }
  }

  /// 루틴 추천 데이터를 Todo 형식으로 변환
  /// 
  /// 입력:
  /// - items: List<Map> (time, activity, tip)
  /// 
  /// 출력:
  /// - List<Map<String, dynamic>> (TodoPage에서 사용하는 형식)
  static List<Map<String, dynamic>> convertToTodoItems(List<dynamic> items) {
    return items.map((item) {
      final time = (item['time'] ?? '').toString();
      final activity = (item['activity'] ?? '').toString();
      final tip = (item['tip'] ?? '').toString();

      // 활동 타입에 따라 아이콘과 색상 결정
      IconData icon;
      Color color;
      
      if (activity.contains('식사') || activity.contains('밥') || activity.contains('이유식')) {
        icon = Icons.restaurant;
        color = Palette.mealBox;
      } else if (activity.contains('목욕') || activity.contains('씻기')) {
        icon = Icons.bathtub;
        color = Palette.washBox;
      } else if (activity.contains('낮잠') || activity.contains('취침') || activity.contains('잠')) {
        icon = Icons.bedtime;
        color = Palette.schoolBox;
      } else if (activity.contains('책') || activity.contains('읽기')) {
        icon = Icons.menu_book;
        color = Palette.schoolBox;
      } else if (activity.contains('놀이') || activity.contains('산책')) {
        icon = Icons.toys;
        color = Palette.washBox;
      } else {
        icon = Icons.access_time;
        color = Palette.mealBox;
      }

      return {
        'time': time,
        'title': activity,
        'content': tip.isNotEmpty ? tip : activity,
        'tip': tip,
        'hashtags': <String>[],
        'createdBy': item['createdBy'] as String?, // 작성자 UID (배우자 필터링용)
        'icon': icon,
        'color': color,
        'done': item['completed'] as bool? ?? false,
        'isPackageActivity': false,
      };
    }).toList();
  }

  /// 루틴 아이템들을 일정(events)으로 변환하여 저장
  /// 
  /// 입력:
  /// - uid: 사용자 ID
  /// - items: 루틴 아이템 리스트 (time, activity, tip)
  /// - date: 날짜 (YYYY-MM-DD 형식)
  Future<void> syncRoutinesToEvents({
    required String uid,
    required List<dynamic> items,
    required String date,
  }) async {
    try {
      // 날짜 파싱
      final dateParts = date.split('-');
      final year = int.parse(dateParts[0]);
      final month = int.parse(dateParts[1]);
      final day = int.parse(dateParts[2]);

      // 기존 루틴 기반 일정 삭제 (중복 방지)
      // 날짜로만 필터링한 후 메모리에서 source 필터링 (인덱스 없이 동작)
      final existingEventsSnapshot = await _db
          .collection('users')
          .doc(uid)
          .collection('events')
          .where('start',
              isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime(year, month, day)),
              isLessThan: Timestamp.fromDate(DateTime(year, month, day + 1)))
          .get();

      // 메모리에서 source가 'routine'인 것만 필터링
      final existingEvents = existingEventsSnapshot.docs
          .where((doc) => doc.data()['source'] == 'routine')
          .toList();

      final batch = _db.batch();
      for (var doc in existingEvents) {
        batch.delete(doc.reference);
      }
      if (existingEvents.isNotEmpty) {
        await batch.commit();
      }

      // 새로운 일정 생성
      final eventsBatch = _db.batch();
      for (var item in items) {
        final timeStr = (item['time'] ?? '').toString();
        final activity = (item['activity'] ?? '').toString();
        final tip = (item['tip'] ?? '').toString();

        if (timeStr.isEmpty || activity.isEmpty) continue;

        // 시간 파싱 (예: "09:30", "9:30", "09시 30분" 등)
        final timeMatch = RegExp(r'(\d{1,2})[:시](\d{1,2})?').firstMatch(timeStr);
        if (timeMatch == null) continue;

        final hour = int.tryParse(timeMatch.group(1) ?? '') ?? 0;
        final minute = int.tryParse(timeMatch.group(2) ?? '') ?? 0;

        final start = DateTime(year, month, day, hour, minute);
        final end = start.add(const Duration(hours: 1)); // 기본 1시간

        final eventRef = _db
            .collection('users')
            .doc(uid)
            .collection('events')
            .doc();

        eventsBatch.set(eventRef, {
          'title': activity,
          'content': tip.isNotEmpty ? tip : activity,
          'location': '',
          'start': Timestamp.fromDate(start),
          'end': Timestamp.fromDate(end),
          'source': 'routine', // 루틴에서 생성된 일정임을 표시
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      await eventsBatch.commit();
      print('✅ [RoutineRepo] 루틴을 일정으로 동기화 완료: ${items.length}개');
    } catch (e) {
      print('❌ [RoutineRepo] 루틴 일정 동기화 실패: $e');
      rethrow;
    }
  }

  /// routine_recommendations 문서에 패키지 정보를 보장
  Future<void> ensureRoutinePackages({
    required String childId,
    required String date,
    required List<String> packages,
  }) async {
    if (packages.isEmpty) return;

    try {
      final recId = '${date}_$childId';
      await _db.collection('routine_recommendations').doc(recId).set(
        {
          'appliedPackages': packages,
          'selectedPackages': packages,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      print('✅ [RoutineRepo] appliedPackages 저장 보정: $packages');
    } catch (e) {
      print('❌ [RoutineRepo] appliedPackages 저장 보정 실패: $e');
    }
  }

  /// 루틴 아이템 완료 상태 업데이트 (동시성 문제 방지를 위해 트랜잭션 사용)
  /// 
  /// 입력:
  /// - childId: 아이 ID
  /// - date: 날짜 (YYYY-MM-DD 형식)
  /// - itemIndex: items 배열에서의 인덱스
  /// - completed: 완료 여부
  Future<void> updateRoutineItemCompletion({
    required String childId,
    required String date,
    required int itemIndex,
    required bool completed,
  }) async {
    try {
      final recId = '${date}_$childId';
      final docRef = _db.collection('routine_recommendations').doc(recId);
      
      // 트랜잭션으로 동시성 문제 방지
      await _db.runTransaction((transaction) async {
        final doc = await transaction.get(docRef);
        
        if (!doc.exists) {
          throw Exception('루틴 추천 데이터를 찾을 수 없습니다.');
        }
        
        final data = doc.data()!;
        final items = List<Map<String, dynamic>>.from(data['items'] as List);
        
        if (itemIndex < 0 || itemIndex >= items.length) {
          throw Exception('유효하지 않은 아이템 인덱스입니다.');
        }
        
        // 완료 상태 업데이트
        items[itemIndex]['completed'] = completed;
        if (completed) {
          items[itemIndex]['completedAt'] = Timestamp.now();
          // 완료한 사람의 UID 저장 (배우자 필터링용)
          final user = FirebaseAuth.instance.currentUser;
          if (user != null) {
            items[itemIndex]['completedBy'] = user.uid;
          }
        } else {
          items[itemIndex].remove('completedAt');
          items[itemIndex].remove('completedBy');
        }
        
        transaction.update(docRef, {
          'items': items,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
      
      print('✅ [RoutineRepo] 루틴 아이템 완료 상태 업데이트: index=$itemIndex, completed=$completed');
    } catch (e) {
      print('❌ [RoutineRepo] 루틴 아이템 완료 상태 업데이트 실패: $e');
      rethrow;
    }
  }

  /// 수동으로 루틴 아이템 추가 (동시성 문제 방지를 위해 트랜잭션 사용)
  /// 
  /// 입력:
  /// - childId: 아이 ID
  /// - date: 날짜 (YYYY-MM-DD 형식)
  /// - time: 시간 (HH:mm 형식)
  /// - activity: 활동명
  /// - tip: 팁 (선택사항)
  /// - tags: 태그 리스트 (선택사항)
  Future<void> addManualRoutineItem({
    required String childId,
    required String date,
    required String time,
    required String activity,
    String? tip,
    List<String>? tags,
  }) async {
    try {
      final recId = '${date}_$childId';
      final docRef = _db.collection('routine_recommendations').doc(recId);
      
      // 트랜잭션으로 동시성 문제 방지
      await _db.runTransaction((transaction) async {
        final doc = await transaction.get(docRef);
        
        // 현재 사용자 UID 가져오기 (작성자 추적용)
        final user = FirebaseAuth.instance.currentUser;
        final createdBy = user?.uid;
        
        // 문서가 없으면 생성
        Map<String, dynamic> newItem = {
          'time': time,
          'activity': activity,
          'tip': tip ?? '',
          'tags': tags ?? [],
          'completed': false,
          'isManual': true, // 수동 추가 표시
          'createdBy': createdBy, // 작성자 UID 저장
        };
        
        if (!doc.exists) {
          // 문서가 없으면 새로 생성
          // 패키지 정보는 children 문서에서 가져오기 (트랜잭션 외부에서 조회)
          final childDoc = await getChildDocument(childId);
          final packages = (childDoc?['selectedPackages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList() ?? [];
          
          transaction.set(docRef, {
            'childId': childId,
            'date': date,
            'items': [newItem],
            'appliedPackages': packages,
            'selectedPackages': packages,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
          print('✅ [RoutineRepo] 새 루틴 문서 생성 및 수동 아이템 추가: $recId');
        } else {
          // 기존 문서에 아이템 추가
          final data = doc.data()!;
          final items = List<Map<String, dynamic>>.from(data['items'] as List);
          
          // 시간순으로 정렬하기 위해 시간을 분으로 변환하는 함수
          int timeToMinutes(String timeStr) {
            final match = RegExp(r'(\d{1,2})[:시](\d{1,2})?').firstMatch(timeStr);
            if (match == null) return 0;
            final hour = int.tryParse(match.group(1) ?? '') ?? 0;
            final minute = int.tryParse(match.group(2) ?? '') ?? 0;
            return hour * 60 + minute;
          }
          
          // 새 아이템 추가
          items.add(newItem);
          
          // 시간순으로 정렬
          items.sort((a, b) {
            final aTime = timeToMinutes((a['time'] ?? '').toString());
            final bTime = timeToMinutes((b['time'] ?? '').toString());
            return aTime.compareTo(bTime);
          });
          
          transaction.update(docRef, {
            'items': items,
            'updatedAt': FieldValue.serverTimestamp(),
          });
          print('✅ [RoutineRepo] 수동 아이템 추가: $recId, activity=$activity');
        }
      });
    } catch (e) {
      print('❌ [RoutineRepo] 수동 아이템 추가 실패: $e');
      rethrow;
    }
  }

  /// 루틴 아이템 삭제 (동시성 문제 방지를 위해 트랜잭션 사용)
  /// 
  /// 입력:
  /// - childId: 아이 ID
  /// - date: 날짜 (YYYY-MM-DD 형식)
  /// - itemIndex: items 배열에서의 인덱스
  Future<void> removeRoutineItem({
    required String childId,
    required String date,
    required int itemIndex,
  }) async {
    try {
      final recId = '${date}_$childId';
      final docRef = _db.collection('routine_recommendations').doc(recId);
      
      // 트랜잭션으로 동시성 문제 방지
      await _db.runTransaction((transaction) async {
        final doc = await transaction.get(docRef);
        
        if (!doc.exists) {
          throw Exception('루틴 추천 데이터를 찾을 수 없습니다.');
        }
        
        final data = doc.data()!;
        final items = List<Map<String, dynamic>>.from(data['items'] as List);
        
        if (itemIndex < 0 || itemIndex >= items.length) {
          throw Exception('유효하지 않은 아이템 인덱스입니다.');
        }
        
        // 아이템 삭제
        items.removeAt(itemIndex);
        
        transaction.update(docRef, {
          'items': items,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
      
      print('✅ [RoutineRepo] 루틴 아이템 삭제: index=$itemIndex');
    } catch (e) {
      print('❌ [RoutineRepo] 루틴 아이템 삭제 실패: $e');
      rethrow;
    }
  }

  /// 루틴 아이템 수정 (동시성 문제 방지를 위해 트랜잭션 사용)
  /// 
  /// 입력:
  /// - childId: 아이 ID
  /// - date: 날짜 (YYYY-MM-DD 형식)
  /// - itemIndex: items 배열에서의 인덱스
  /// - newTitle: 새로운 제목
  /// - newTime: 새로운 시간 (HH:mm 형식)
  Future<void> updateRoutineItem({
    required String childId,
    required String date,
    required int itemIndex,
    required String newTitle,
    required String newTime,
  }) async {
    try {
      final recId = '${date}_$childId';
      final docRef = _db.collection('routine_recommendations').doc(recId);
      
      // 트랜잭션으로 동시성 문제 방지
      await _db.runTransaction((transaction) async {
        final doc = await transaction.get(docRef);
        
        if (!doc.exists) {
          throw Exception('루틴 추천 데이터를 찾을 수 없습니다.');
        }
        
        final data = doc.data()!;
        final items = List<Map<String, dynamic>>.from(data['items'] as List);
        
        if (itemIndex < 0 || itemIndex >= items.length) {
          throw Exception('유효하지 않은 아이템 인덱스입니다.');
        }
        
        // 아이템 수정
        items[itemIndex]['title'] = newTitle;
        items[itemIndex]['time'] = newTime;
        items[itemIndex]['content'] = newTitle; // content도 함께 업데이트
        // activity도 업데이트 (routine_recommendations 형식에 맞춤)
        if (items[itemIndex].containsKey('activity')) {
          items[itemIndex]['activity'] = newTitle;
        }
        
        // 시간순으로 정렬
        int timeToMinutes(String timeStr) {
          final match = RegExp(r'(\d{1,2})[:시](\d{1,2})?').firstMatch(timeStr);
          if (match == null) return 0;
          final hour = int.tryParse(match.group(1) ?? '') ?? 0;
          final minute = int.tryParse(match.group(2) ?? '') ?? 0;
          return hour * 60 + minute;
        }
        
        items.sort((a, b) {
          final aTime = timeToMinutes((a['time'] ?? '').toString());
          final bTime = timeToMinutes((b['time'] ?? '').toString());
          return aTime.compareTo(bTime);
        });
        
        transaction.update(docRef, {
          'items': items,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
      
      print('✅ [RoutineRepo] 루틴 아이템 수정: index=$itemIndex, title=$newTitle, time=$newTime');
    } catch (e) {
      print('❌ [RoutineRepo] 루틴 아이템 수정 실패: $e');
      rethrow;
    }
  }
}

