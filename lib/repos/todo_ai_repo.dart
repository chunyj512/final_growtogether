import 'dart:convert';
import 'package:http/http.dart' as http;

/// Firebase Functions 프록시를 통해 안전하게 OpenAI에 요청.
/// - 웹 번들에 키가 포함되지 않음
/// - 동일한 페이로드 구조( model + messages ) 유지
class TodoAiRepo {
  static const String _base =
      String.fromEnvironment('API_BASE', defaultValue: '/api');

  // Firebase Functions 직접 호출용 (Cloud Functions v2)
  static const String _functionsBase =
      'https://asia-northeast3-growtogether-32133.cloudfunctions.net';

  // ============================================
  // 공통 헬퍼 함수들
  // ============================================

  /// HTTP 에러 처리
  void _handleHttpError(http.Response resp) {
    if (resp.statusCode == 429) {
      throw Exception('OpenAI API 할당량이 초과되었습니다. 잠시 후 다시 시도해주세요.');
    }
    
    if (resp.statusCode == 401) {
      throw Exception('API 인증에 실패했습니다. 관리자에게 문의해주세요.');
    }

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      try {
        final errorJson = jsonDecode(resp.body) as Map<String, dynamic>;
        throw Exception('프록시 오류 ${resp.statusCode}: ${errorJson['error'] ?? resp.body}');
      } catch (_) {
        throw Exception('proxy ${resp.statusCode}: ${resp.body}');
      }
    }
  }

  /// GPT 응답에서 JSON 추출
  Map<String, dynamic> _extractJsonFromResponse(String content) {
    final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(content);
    final jsonStr = jsonMatch != null ? jsonMatch.group(0)! : content;
    
    try {
      return jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  /// API 호출 공통 로직
  Future<http.Response> _callApi(String url, Map<String, dynamic> payload) async {
    final resp = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    
    _handleHttpError(resp);
    return resp;
  }

  /// 입력:
  /// - task: 사용자 입력 텍스트
  /// - mySchedule / partnerSchedule: List<Map> (CalendarEvent.toJson())
  /// - myFeeling / partnerFeeling: 😀 같은 이모지/텍스트
  ///
  /// 출력(Map):
  /// - time: "HH:mm"
  /// - reason: "문장"
  /// - assignedTo: "me" | "partner"
  Future<Map<String, dynamic>> recommendTodo({
    required String task,
    required List<Map<String, dynamic>> mySchedule,
    required String myFeeling,
    required List<Map<String, dynamic>> partnerSchedule,
    required String partnerFeeling,
  }) async {
    const systemPrompt = '''
너는 육아 일정 비서야.
규칙:
1. 아침(06:00~09:00) → 기상, 아침밥, 등원, 출근 준비
2. 오전(09:00~12:00) → 가벼운 집안일, 장보기
3. 오후(12:00~17:00) → 아이 하원, 놀이, 병원
4. 저녁(17:00~21:00) → 저녁식사, 목욕, 가족 시간
5. 밤(21:00~23:00) → 정리, 내일 준비
6. 이미 등록된 일정과 겹치면 절대 추천하지 않는다
7. 추천할 때 누구에게 할당할지도 (me | partner) 기분·피로도·일정을 고려한다

반드시 JSON 형식으로만 답하라:
{
  "assignedTo": "me" | "partner",
  "time": "HH:mm",
  "reason": "설명"
}
''';

    final userPayload = jsonEncode({
      'task': task,
      'mySchedule': mySchedule,
      'myFeeling': myFeeling,
      'partnerSchedule': partnerSchedule,
      'partnerFeeling': partnerFeeling,
    });

    final payload = {
      'model': 'gpt-4o-mini',
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': userPayload},
      ],
    };

    final resp = await _callApi('$_base/openai/chat', payload);
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    final content = body['choices']?[0]?['message']?['content']?.toString() ?? '{}';

    final parsed = _extractJsonFromResponse(content);
    return {
      'assignedTo': (parsed['assignedTo'] ?? 'me').toString(),
      'time': (parsed['time'] ?? '08:00').toString(),
      'reason': (parsed['reason'] ?? '기본 추천').toString(),
    };
  }

  /// 계획에 대한 상세 설명 생성 (GPT)
  /// 
  /// 입력:
  /// - task: 사용자가 입력한 계획 텍스트
  /// 
  /// 출력(Map):
  /// - category: 카테고리 (예: "몬테소리", "일상", "육아" 등)
  /// - purpose: 오늘의 목적
  /// - materials: 준비물
  /// - method: 진행방법 (번호 목록 형식)
  /// - conversationExamples: 대화 예시
  /// - developmentPoints: 발달 포인트 (불릿 형식)
  /// - recordPoints: 기록 포인트 (불릿 형식)
  Future<Map<String, dynamic>> explainTaskDetailed({
    required String task,
  }) async {
    print('🔗 [explainTaskDetailed] 호출 시작: task=$task');
    
    const systemPrompt = '''
너는 육아 전문가야. 부모가 입력한 계획에 대해 상세하고 실용적인 가이드를 제공해줘.

다음 JSON 형식으로만 답변해줘:
{
  "category": "카테고리명 (예: 몬테소리, 일상, 육아 등)",
  "purpose": "오늘의 목적을 1-2문장으로 설명",
  "materials": "준비물을 나열 (예: 컵 2개, 물, 스폰지 등)",
  "method": "진행방법을 번호로 나열 (각 줄은 1. 2. 3. 형식)",
  "conversationExamples": "아이와 나눌 대화 예시를 따옴표로 구분",
  "developmentPoints": "발달 포인트를 · 로 구분하여 나열",
  "recordPoints": "기록 포인트를 · 로 구분하여 나열"
}

규칙:
- 육아 맥락에서 실용적이고 구체적으로 작성
- 따뜻하고 격려하는 톤 유지
- 각 섹션은 2-3줄 정도로 간결하게
- 진행방법은 번호 목록 형식 (1. 2. 3.)
- 발달 포인트와 기록 포인트는 불릿 형식 (·)
''';

    final userPrompt = '다음 계획에 대해 상세 가이드를 작성해줘: $task';

    final payload = {
      'model': 'gpt-4o-mini',
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': userPrompt},
      ],
    };

    final apiUrl = '$_functionsBase/openaiChat';
    print('📤 [explainTaskDetailed] API 호출: $apiUrl');

    try {
      final resp = await _callApi(apiUrl, payload);
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      final content = body['choices']?[0]?['message']?['content']?.toString() ?? '{}';

      print('📝 [explainTaskDetailed] GPT 응답 내용: ${content.substring(0, content.length > 200 ? 200 : content.length)}...');

      final parsed = _extractJsonFromResponse(content);
      print('✅ [explainTaskDetailed] 파싱 성공');
      
      return {
        'category': parsed['category']?.toString() ?? '일상',
        'purpose': parsed['purpose']?.toString() ?? '계획을 통해 아이와 함께 의미있는 시간을 보내요.',
        'materials': parsed['materials']?.toString() ?? '',
        'method': parsed['method']?.toString() ?? '',
        'conversationExamples': parsed['conversationExamples']?.toString() ?? '',
        'developmentPoints': parsed['developmentPoints']?.toString() ?? '',
        'recordPoints': parsed['recordPoints']?.toString() ?? '',
      };
    } catch (e) {
      print('❌ [explainTaskDetailed] 에러 발생: $e');
      rethrow;
    }
  }

  /// 계획에 대한 설명 생성 (GPT)
  /// 
  /// 입력:
  /// - task: 사용자가 입력한 계획 텍스트
  /// 
  /// 출력(String):
  /// - explanation: 계획에 대한 설명
  Future<String> explainTask({
    required String task,
  }) async {
    const systemPrompt = '''
너는 육아 도우미야. 부모가 입력한 계획에 대해 친절하고 실용적인 설명을 제공해줘.
- 계획의 목적과 중요성을 설명해줘
- 육아 맥락에서 왜 이 계획이 유용한지 설명해줘
- 필요하다면 간단한 팁도 제공해줘
- 따뜻하고 격려하는 톤으로 작성해줘
- 2-3문장 정도로 간결하게 작성해줘
''';

    final userPrompt = '다음 계획에 대해 설명해줘: $task';

    final payload = {
      'model': 'gpt-4o-mini',
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': userPrompt},
      ],
    };

    final resp = await _callApi('$_base/openai/chat', payload);
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    return body['choices']?[0]?['message']?['content']?.toString() ?? 
        '계획에 대한 설명을 생성할 수 없습니다.';
  }

  /// AI 루틴 추천 (recommendRoutineV2 Function 호출)
  /// 
  /// 입력:
  /// - childId: 아이 ID
  /// - date: 날짜 (YYYY-MM-DD 형식)
  /// 
  /// 출력(Map):
  /// - recId: 추천 ID
  /// - items: List<Map> (time, activity, tip)
  /// - appliedPackages: 적용된 패키지 ID 리스트
  Future<Map<String, dynamic>> recommendRoutine({
    required String childId,
    required String date,
  }) async {
    print('🔗 [recommendRoutine] 호출 시작 (V2 Cloud Function)');
    print('   URL: $_functionsBase/recommendRoutineV2');
    print('   childId: $childId, date: $date');

    try {
      final resp = await _callApi(
        '$_functionsBase/recommendRoutineV2',
        {'childId': childId, 'date': date, 'forceRegenerate': true, 'noRandom': false},
      );

      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      print('✅ [recommendRoutine] 성공: recId=${body['recId']}, items=${body['items']?.length ?? 0}개');
      print('📦 [recommendRoutine] appliedPackages: ${body['appliedPackages']}');
      
      return body;
    } catch (e) {
      print('❌ [recommendRoutine] 에러: $e');
      rethrow;
    }
  }

  /// 루틴 완료 체크 및 포인트 적립
  /// 
  /// 입력:
  /// - recId: 루틴 추천 ID (예: "2025-06-15_test_child")
  /// - time: 루틴 시간 (예: "09:00")
  /// - completed: 완료 여부
  /// - userId: 사용자 ID
  /// 
  /// 출력(Map):
  /// - ok: 성공 여부
  /// - addedPoint: 적립된 포인트
  /// - totalPoints: 총 포인트
  Future<Map<String, dynamic>> checkRoutine({
    required String recId,
    required String time,
    required bool completed,
    required String userId,
  }) async {
    print('🔗 [checkRoutine] 호출 시작');
    print('   URL: $_functionsBase/checkRoutine');
    print('   recId: $recId, time: $time, completed: $completed, userId: $userId');

    try {
      final resp = await _callApi(
        '$_functionsBase/checkRoutine',
        {
          'recId': recId,
          'time': time,
          'completed': completed,
          'userId': userId,
        },
      );

      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      print('✅ [checkRoutine] 성공: addedPoint=${body['addedPoint']}, totalPoints=${body['totalPoints']}');
      
      return body;
    } catch (e) {
      print('❌ [checkRoutine] 에러: $e');
      rethrow;
    }
  }
}
