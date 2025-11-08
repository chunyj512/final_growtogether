import 'package:cloud_firestore/cloud_firestore.dart';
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
  Future<Map<String, dynamic>?> getChildDocument(String childId) async {
    try {
      final doc = await _db.collection('children').doc(childId).get();
      if (doc.exists) {
        return doc.data();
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
        'hashtags': <String>[], // 필요시 태그 추가 가능
        'parent': 'all', // 기본값
        'icon': icon,
        'color': color,
        'done': false,
        'isPackageActivity': false,
      };
    }).toList();
  }
}

