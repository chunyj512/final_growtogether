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
    // 1) 시스템 프롬프트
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

    // 2) 사용자 프롬프트(일정/감정/요청 태스크를 JSON으로 전달)
    final userPayload = jsonEncode({
      'task': task,
      'mySchedule': mySchedule,
      'myFeeling': myFeeling,
      'partnerSchedule': partnerSchedule,
      'partnerFeeling': partnerFeeling,
    });

    // 3) Chat Completions 페이로드
    final payload = {
      'model': 'gpt-4o-mini',
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': userPayload},
      ],
    };

    // 4) 프록시 호출
    final resp = await http.post(
      Uri.parse('$_base/openai/chat'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (resp.statusCode == 429) {
      throw Exception('OpenAI API 할당량이 초과되었습니다. 잠시 후 다시 시도해주세요.');
    }
    
    if (resp.statusCode == 401) {
      throw Exception('API 인증에 실패했습니다. 관리자에게 문의해주세요.');
    }

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      // 에러 응답 파싱 시도
      try {
        final errorJson = jsonDecode(resp.body) as Map<String, dynamic>;
        throw Exception('프록시 오류 ${resp.statusCode}: ${errorJson['error'] ?? resp.body}');
      } catch (_) {
        throw Exception('proxy ${resp.statusCode}: ${resp.body}');
      }
    }

    // 5) 응답 파싱
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    final content = body['choices']?[0]?['message']?['content']?.toString() ?? '{}';

    // 모델이 코드블록/텍스트를 섞어줄 수 있어 안전 파싱
    final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(content);
    final jsonStr = jsonMatch != null ? jsonMatch.group(0)! : content;

    try {
      final parsed = jsonDecode(jsonStr) as Map<String, dynamic>;
      final assignedTo = (parsed['assignedTo'] ?? 'me').toString();
      final time = (parsed['time'] ?? '08:00').toString();
      final reason = (parsed['reason'] ?? '기본 추천').toString();
      return {
        'assignedTo': assignedTo,
        'time': time,
        'reason': reason,
      };
    } catch (_) {
      // 파싱 실패 시 기본값
      return {
        'assignedTo': 'me',
        'time': '08:00',
        'reason': '기본 추천',
      };
    }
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
    
    // 시스템 프롬프트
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

    // 사용자 프롬프트
    final userPrompt = '다음 계획에 대해 상세 가이드를 작성해줘: $task';

    // Chat Completions 페이로드
    final payload = {
      'model': 'gpt-4o-mini',
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': userPrompt},
      ],
    };

    // 로컬 개발 환경에서는 Firebase Functions 직접 URL 사용
    final apiUrl = '$_functionsBase/openaiChat';
    print('📤 [explainTaskDetailed] API 호출: $apiUrl');

    try {
      // Firebase Functions 직접 호출
      final resp = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      print('📊 [explainTaskDetailed] 응답 상태: ${resp.statusCode}');
      print('📄 [explainTaskDetailed] 응답 본문: ${resp.body.substring(0, resp.body.length > 500 ? 500 : resp.body.length)}');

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

      // 응답 파싱
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      final content = body['choices']?[0]?['message']?['content']?.toString() ?? '{}';

      print('📝 [explainTaskDetailed] GPT 응답 내용: ${content.substring(0, content.length > 200 ? 200 : content.length)}...');

      // JSON 추출
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(content);
      final jsonStr = jsonMatch != null ? jsonMatch.group(0)! : content;

      try {
        final parsed = jsonDecode(jsonStr) as Map<String, dynamic>;
        print('✅ [explainTaskDetailed] 파싱 성공');
        return {
          'category': parsed['category']?.toString() ?? '일상',
          'purpose': parsed['purpose']?.toString() ?? '',
          'materials': parsed['materials']?.toString() ?? '',
          'method': parsed['method']?.toString() ?? '',
          'conversationExamples': parsed['conversationExamples']?.toString() ?? '',
          'developmentPoints': parsed['developmentPoints']?.toString() ?? '',
          'recordPoints': parsed['recordPoints']?.toString() ?? '',
        };
      } catch (e) {
        print('⚠️ [explainTaskDetailed] JSON 파싱 실패: $e');
        print('📄 파싱 시도한 내용: $jsonStr');
        // 파싱 실패 시 기본값
        return {
          'category': '일상',
          'purpose': '계획을 통해 아이와 함께 의미있는 시간을 보내요.',
          'materials': '',
          'method': '',
          'conversationExamples': '',
          'developmentPoints': '',
          'recordPoints': '',
        };
      }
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
    // 시스템 프롬프트
    const systemPrompt = '''
너는 육아 도우미야. 부모가 입력한 계획에 대해 친절하고 실용적인 설명을 제공해줘.
- 계획의 목적과 중요성을 설명해줘
- 육아 맥락에서 왜 이 계획이 유용한지 설명해줘
- 필요하다면 간단한 팁도 제공해줘
- 따뜻하고 격려하는 톤으로 작성해줘
- 2-3문장 정도로 간결하게 작성해줘
''';

    // 사용자 프롬프트
    final userPrompt = '다음 계획에 대해 설명해줘: $task';

    // Chat Completions 페이로드
    final payload = {
      'model': 'gpt-4o-mini',
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': userPrompt},
      ],
    };

    // 프록시 호출
    final resp = await http.post(
      Uri.parse('$_base/openai/chat'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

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

    // 응답 파싱
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    final content = body['choices']?[0]?['message']?['content']?.toString() ?? 
        '계획에 대한 설명을 생성할 수 없습니다.';
    
    return content;
  }

  /// AI 루틴 추천 (recommendRoutine Function 호출)
  /// 
  /// 입력:
  /// - childId: 아이 ID
  /// - date: 날짜 (YYYY-MM-DD 형식)
  /// 
  /// 출력(Map):
  /// - recId: 추천 ID
  /// - items: List<Map> (time, activity, tip)
  Future<Map<String, dynamic>> recommendRoutine({
    required String childId,
    required String date,
  }) async {
    print('🔗 [recommendRoutine] 호출 시작');
    print('   URL: $_functionsBase/recommendRoutine');
    print('   childId: $childId, date: $date');

    try {
      final resp = await http.post(
        Uri.parse('$_functionsBase/recommendRoutine'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'childId': childId,
          'date': date,
        }),
      );

      print('📊 [recommendRoutine] 응답 상태: ${resp.statusCode}');
      print('📄 [recommendRoutine] 응답 본문: ${resp.body}');

      if (resp.statusCode == 429) {
        throw Exception('OpenAI API 할당량이 초과되었습니다. 잠시 후 다시 시도해주세요.');
      }
      
      if (resp.statusCode == 401) {
        throw Exception('API 인증에 실패했습니다. 관리자에게 문의해주세요.');
      }

      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        try {
          final errorJson = jsonDecode(resp.body) as Map<String, dynamic>;
          throw Exception('Functions 오류 ${resp.statusCode}: ${errorJson['error'] ?? resp.body}');
        } catch (_) {
          throw Exception('Functions ${resp.statusCode}: ${resp.body}');
        }
      }

      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      print('✅ [recommendRoutine] 성공: recId=${body['recId']}, items=${body['items']?.length ?? 0}개');
      
      return body;
    } catch (e) {
      print('❌ [recommendRoutine] 에러: $e');
      rethrow;
    }
  }
}
