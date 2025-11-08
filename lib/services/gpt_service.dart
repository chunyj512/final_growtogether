import 'dart:convert';
import 'package:http/http.dart' as http;

/// Firebase Functions 직접 호출 방식으로 OpenAI API 사용
class GptService {
  // Firebase Functions 직접 호출용 (Cloud Functions v2)
  static const String _functionsBase =
      'https://asia-northeast3-growtogether-32133.cloudfunctions.net';

  Future<String> getAnswerFromMessages(List<Map<String, String>> messages) async {
    final payload = {
      'model': 'gpt-4o-mini',
      'messages': messages,
    };

    try {
      final resp = await http.post(
        Uri.parse('$_functionsBase/openaiChat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
      
      if (resp.statusCode == 429) {
        return 'OpenAI API 할당량이 초과되었습니다. 잠시 후 다시 시도해주세요.';
      }
      
      if (resp.statusCode == 401) {
        return 'API 인증에 실패했습니다. 관리자에게 문의해주세요.';
      }
      
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final json = jsonDecode(resp.body) as Map<String, dynamic>;
        final choices = json['choices'] as List?;
        final content = choices?[0]?['message']?['content'] ?? '';
        return content.toString();
      }
      
      // 에러 응답 파싱 시도
      try {
        final errorJson = jsonDecode(resp.body) as Map<String, dynamic>;
        throw Exception('서버 오류 ${resp.statusCode}: ${errorJson['error'] ?? resp.body}');
      } catch (_) {
        throw Exception('서버 오류 ${resp.statusCode}: ${resp.body}');
      }
    } catch (e) {
      // 네트워크 오류나 기타 예외 처리
      if (e.toString().contains('서버 오류')) {
        rethrow;
      }
      throw Exception('네트워크 오류: $e');
    }
  }
}
