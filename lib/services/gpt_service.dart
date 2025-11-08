import 'dart:convert';
import 'package:http/http.dart' as http;

/// 웹/네이티브 공통: Functions 프록시(/api/openai/chat)만 사용
class GptService {
  static const String _base =
  String.fromEnvironment('API_BASE', defaultValue: '/api');

  Future<String> getAnswerFromMessages(List<Map<String, String>> messages) async {
    // 웹에서는 절대 .env 키를 사용하지 않음. (키 노출 방지)
    // 필요한 경우 네이티브 전용 경로에서만 dotenv/SDK를 쓴다.
    final payload = {
      'model': 'gpt-4o-mini',
      'messages': messages,
    };

    try {
      final resp = await http.post(
        Uri.parse('$_base/openai/chat'),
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
        return '오류: ${errorJson['error'] ?? resp.statusCode}';
      } catch (_) {
        return '프록시 오류: ${resp.statusCode}\n${resp.body}';
      }
    } catch (e) {
      return '네트워크 오류: $e';
    }
  }
}
