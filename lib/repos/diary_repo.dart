import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

/// 일기 생성 관련 API 호출을 담당하는 Repository
class DiaryRepo {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  // Firebase Functions 직접 호출용 (Cloud Functions v2)
  static const String _functionsBase =
      'https://asia-northeast3-growtogether-32133.cloudfunctions.net';

  /// HTTP 에러 처리
  void _handleHttpError(http.Response resp) {
    if (resp.statusCode == 429) {
      throw Exception('API 할당량이 초과되었습니다. 잠시 후 다시 시도해주세요.');
    }
    
    if (resp.statusCode == 401) {
      throw Exception('API 인증에 실패했습니다. 관리자에게 문의해주세요.');
    }

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      try {
        final errorJson = jsonDecode(resp.body) as Map<String, dynamic>;
        throw Exception('서버 오류 ${resp.statusCode}: ${errorJson['error'] ?? resp.body}');
      } catch (_) {
        throw Exception('서버 오류 ${resp.statusCode}: ${resp.body}');
      }
    }
  }

  /// 일기 생성 API 호출
  /// 
  /// 입력:
  /// - childId: 아이 ID
  /// - date: 날짜 (YYYY-MM-DD 형식)
  /// - selectedTimes: 선택된 활동 시간 리스트 (예: ['07:00', '09:00'])
  /// - userNote: 부모가 추가로 입력한 메모
  /// - activities: 일정 데이터 리스트 (선택사항, 있으면 이것을 사용)
  /// 
  /// 출력(Map):
  /// - preview: 생성된 일기 내용
  /// - pointsToUse: 사용할 포인트
  Future<Map<String, dynamic>> generateDiary({
    required String childId,
    required String date,
    List<String>? selectedTimes,
    String? userNote,
    List<Map<String, dynamic>>? activities,
  }) async {
    print('🔗 [generateDiary] 호출 시작');
    print('   URL: $_functionsBase/generateDiary');
    print('   childId: $childId, date: $date');
    print('   selectedTimes: $selectedTimes, userNote: $userNote');
    print('   activities: ${activities?.length ?? 0}개');

    try {
      final payload = {
        'childId': childId,
        'date': date,
        if (selectedTimes != null) 'selectedTimes': selectedTimes,
        if (userNote != null && userNote.isNotEmpty) 'userNote': userNote,
        if (activities != null && activities.isNotEmpty) 'activities': activities,
      };

      final resp = await http.post(
        Uri.parse('$_functionsBase/generateDiary'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      _handleHttpError(resp);

      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      print('✅ [generateDiary] 성공: preview 길이=${body['preview']?.toString().length ?? 0}자');
      
      return {
        'preview': body['preview']?.toString() ?? '',
        'pointsToUse': body['pointsToUse'] ?? 30,
      };
    } catch (e) {
      print('❌ [generateDiary] 에러: $e');
      rethrow;
    }
  }

  /// 일기 저장
  /// 
  /// 입력:
  /// - childId: 아이 ID
  /// - date: 날짜 (YYYY-MM-DD 형식)
  /// - content: 일기 내용
  /// - selectedActivities: 선택된 활동 리스트
  /// - additionalNote: 추가 메모
  /// - selectedTags: 선택된 태그 리스트
  /// - pointsUsed: 사용된 포인트
  Future<void> saveDiary({
    required String childId,
    required String date,
    required String content,
    List<Map<String, dynamic>>? selectedActivities,
    String? additionalNote,
    List<String>? selectedTags,
    int pointsUsed = 30,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('로그인이 필요합니다.');
    }

    print('💾 [saveDiary] 일기 저장 시작');
    print('   childId: $childId, date: $date');

    try {
      // users/{uid}/diaries/{date} 형식으로 저장
      final diaryRef = _db
          .collection('users')
          .doc(user.uid)
          .collection('diaries')
          .doc(date);

      await diaryRef.set({
        'childId': childId,
        'date': date,
        'content': content,
        'selectedActivities': selectedActivities ?? [],
        'additionalNote': additionalNote ?? '',
        'selectedTags': selectedTags ?? [],
        'pointsUsed': pointsUsed,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      print('✅ [saveDiary] 일기 저장 성공: $date');
    } catch (e) {
      print('❌ [saveDiary] 일기 저장 실패: $e');
      rethrow;
    }
  }

  /// 특정 날짜의 일기 조회 (자신의 일기만)
  /// 
  /// 입력:
  /// - date: 날짜 (YYYY-MM-DD 형식)
  /// 
  /// 출력(Map<String, dynamic>?): 일기 데이터 (없으면 null)
  Future<Map<String, dynamic>?> getDiary(String date) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('로그인이 필요합니다.');
    }

    print('📖 [getDiary] 일기 조회 시작: $date');

    try {
      final diaryDoc = await _db
          .collection('users')
          .doc(user.uid)
          .collection('diaries')
          .doc(date)
          .get();

      if (!diaryDoc.exists) {
        print('⚠️ [getDiary] 일기 없음: $date');
        return null;
      }

      final data = diaryDoc.data();
      print('✅ [getDiary] 일기 조회 성공: $date');
      return data;
    } catch (e) {
      print('❌ [getDiary] 일기 조회 실패: $e');
      rethrow;
    }
  }

  /// 특정 날짜의 일기 조회 (자신과 배우자의 일기 모두)
  /// 
  /// 입력:
  /// - date: 날짜 (YYYY-MM-DD 형식)
  /// - partnerUid: 배우자 UID (선택사항, 없으면 users 문서에서 조회)
  /// 
  /// 출력(Map<String, List<Map<String, dynamic>>>): 
  ///   - 'myDiary': 자신의 일기 (없으면 null)
  ///   - 'partnerDiary': 배우자의 일기 (없으면 null)
  Future<Map<String, Map<String, dynamic>?>> getDiariesWithPartner(
    String date, {
    String? partnerUid,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('로그인이 필요합니다.');
    }

    print('📖 [getDiariesWithPartner] 일기 조회 시작: $date');

    try {
      // 배우자 UID 조회 (파라미터로 제공되지 않은 경우)
      String? spouseUid = partnerUid;
      if (spouseUid == null) {
        final userDoc = await _db.collection('users').doc(user.uid).get();
        if (userDoc.exists) {
          spouseUid = userDoc.data()?['spouseUid'] as String?;
        }
      }

      // 자신의 일기 조회
      final myDiaryDoc = await _db
          .collection('users')
          .doc(user.uid)
          .collection('diaries')
          .doc(date)
          .get();

      Map<String, dynamic>? myDiary;
      if (myDiaryDoc.exists) {
        myDiary = myDiaryDoc.data();
      }

      // 배우자의 일기 조회 (배우자가 있는 경우)
      Map<String, dynamic>? partnerDiary;
      if (spouseUid != null) {
        final partnerDiaryDoc = await _db
            .collection('users')
            .doc(spouseUid)
            .collection('diaries')
            .doc(date)
            .get();

        if (partnerDiaryDoc.exists) {
          partnerDiary = partnerDiaryDoc.data();
        }
      }

      print('✅ [getDiariesWithPartner] 일기 조회 성공: 내 일기=${myDiary != null}, 배우자 일기=${partnerDiary != null}');
      
      return {
        'myDiary': myDiary,
        'partnerDiary': partnerDiary,
      };
    } catch (e) {
      print('❌ [getDiariesWithPartner] 일기 조회 실패: $e');
      rethrow;
    }
  }

  /// 특정 날짜에 일기가 있는지 확인
  /// 
  /// 입력:
  /// - date: 날짜 (YYYY-MM-DD 형식)
  /// 
  /// 출력(bool): 일기가 있으면 true
  Future<bool> hasDiary(String date) async {
    final diary = await getDiary(date);
    return diary != null;
  }

  /// 특정 월의 일기 목록 조회 (성능 최적화용, 자신과 배우자 모두)
  /// 
  /// 입력:
  /// - year: 연도
  /// - month: 월 (1-12)
  /// - partnerUid: 배우자 UID (선택사항)
  /// 
  /// 출력(Set<String>): 일기가 있는 날짜들의 Set (YYYY-MM-DD 형식)
  Future<Set<String>> getDiaryDatesForMonth(int year, int month, {String? partnerUid}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('로그인이 필요합니다.');
    }

    print('📅 [getDiaryDatesForMonth] 월별 일기 조회 시작: $year-$month');

    try {
      // 배우자 UID 조회 (파라미터로 제공되지 않은 경우)
      String? spouseUid = partnerUid;
      if (spouseUid == null) {
        final userDoc = await _db.collection('users').doc(user.uid).get();
        if (userDoc.exists) {
          spouseUid = userDoc.data()?['spouseUid'] as String?;
        }
      }

      // 해당 월의 첫날과 마지막날 계산
      final firstDay = DateTime(year, month, 1);
      final lastDay = DateTime(year, month + 1, 0);
      
      final startDate = DateFormat('yyyy-MM-dd').format(firstDay);
      final endDate = DateFormat('yyyy-MM-dd').format(lastDay);

      final diaryDates = <String>{};

      // 자신의 일기 조회
      final myDiariesSnapshot = await _db
          .collection('users')
          .doc(user.uid)
          .collection('diaries')
          .where('date', isGreaterThanOrEqualTo: startDate)
          .where('date', isLessThanOrEqualTo: endDate)
          .get();

      diaryDates.addAll(
        myDiariesSnapshot.docs.map((doc) => doc.id),
      );

      // 배우자의 일기 조회 (배우자가 있는 경우)
      if (spouseUid != null) {
        final partnerDiariesSnapshot = await _db
            .collection('users')
            .doc(spouseUid)
            .collection('diaries')
            .where('date', isGreaterThanOrEqualTo: startDate)
            .where('date', isLessThanOrEqualTo: endDate)
            .get();

        diaryDates.addAll(
          partnerDiariesSnapshot.docs.map((doc) => doc.id),
        );
      }

      print('✅ [getDiaryDatesForMonth] 일기 조회 성공: ${diaryDates.length}개');
      return diaryDates;
    } catch (e) {
      print('❌ [getDiaryDatesForMonth] 일기 조회 실패: $e');
      rethrow;
    }
  }
}

