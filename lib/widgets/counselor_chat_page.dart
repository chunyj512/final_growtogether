import 'package:flutter/material.dart';
import 'package:growtogether/services/gpt_service.dart';
import 'package:growtogether/theme/palette.dart';
import 'package:growtogether/widgets/todo_recommend_popup.dart';
import 'package:provider/provider.dart';
import 'package:growtogether/providers/todo_provider.dart';
import 'package:growtogether/utils/gpt_utils.dart';
import 'package:growtogether/providers/calendar_provider.dart';
import 'package:growtogether/screens/add_schedule_bottom_screen.dart';
import 'package:growtogether/screens/home_page.dart';
import 'package:growtogether/screens/calendar_screen.dart';
import 'package:growtogether/screens/todo_page.dart';
import 'package:growtogether/screens/settings_screen.dart';
import 'package:growtogether/utils/page_transitions.dart';

class CounselorChatPage extends StatefulWidget {
  final String counselorName;
  final String imagePath;
  final Color themeColor;
  final String systemPrompt;

  const CounselorChatPage({
    super.key,
    required this.counselorName,
    required this.imagePath,
    required this.themeColor,
    required this.systemPrompt,
  });

  @override
  State<CounselorChatPage> createState() => _CounselorChatPageState();
}

class _CounselorChatPageState extends State<CounselorChatPage> {
  final List<Map<String, String>> _chatHistory = [];
  final TextEditingController _controller = TextEditingController();

  bool _showPopup = false;
  String _todoSuggestion = "";

  Future<void> _sendMessage() async {
    final question = _controller.text.trim();
    if (question.isEmpty) return;

    setState(() {
      _chatHistory.add({'role': 'user', 'message': question});
      _controller.clear();
    });

    final messages = _buildMessagesForGPT(widget.systemPrompt);
    final result = await GptService().getAnswerFromMessages(messages);

    setState(() {
      _chatHistory.add({'role': 'assistant', 'message': result});
    });

    final actions = extractRecommendedActions(result);
    if (actions.isNotEmpty) {
      setState(() {
        _todoSuggestion = actions.first; // 예시: 첫 번째 행동만 보여줌
        _showPopup = true;
      });
    }
  }

  void _addTodoAndCalendar(Map<String, String> todo) {
    // TodoProvider에 Map 형태로 추가
    context.read<TodoProvider>().addTodo(todo);

    // Calendar에는 title만 넘겨서 추가
    final today = DateTime.now();
    final event = CalendarEvent(title: todo['title'] ?? '제목 없음', date: today);
    context.read<CalendarProvider>().addEvent(event);
  }



  List<Map<String, String>> _buildMessagesForGPT(String systemPrompt) {
    final messages = <Map<String, String>>[
      {"role": "system", "content": systemPrompt},
    ];

    for (final chat in _chatHistory) {
      messages.add({
        "role": chat["role"]!,
        "content": chat["message"]!,
      });
    }

    return messages;
  }

  Widget _buildChatCard(String role, String message) {
    final isUser = role == 'user';

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12.0),
        padding: const EdgeInsets.all(12.0),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: isUser ? Palette.softRed : widget.themeColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(message, style: const TextStyle(fontSize: 15)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F9F9),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // 헤더
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back_ios, size: 20),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundImage: AssetImage(widget.imagePath),
                        radius: 16,
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.counselorName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Palette.mainRed,
                            ),
                          ),
                          const Text(
                            '• Online',
                            style: TextStyle(
                              color: Color(0xFF4A705E),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const Icon(Icons.settings, color: Palette.greyText),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                const Text(
                  '이 시기에는 이런 질문이 많아요 😊',
                  style: TextStyle(fontSize: 15, color: Palette.black),
                ),
                const SizedBox(height: 12),

                // 채팅 리스트
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    itemCount: _chatHistory.length,
                    itemBuilder: (context, index) {
                      final role = _chatHistory[index]['role']!;
                      final message = _chatHistory[index]['message']!;
                      return _buildChatCard(role, message);
                    },
                  ),
                ),

                // 메시지 입력창
                Container(
                  margin: const EdgeInsets.all(16.0),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30.0),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration.collapsed(
                            hintText: '궁금한 점을 뭐든지 물어보세요',
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send, color: Palette.mainRed),
                        onPressed: _sendMessage,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // 🟡 추천 일정 팝업
            if (_showPopup)
              TodoRecommendPopup(
                recommendationText: _todoSuggestion,
                onAdd: () {
                  _addTodoAndCalendar({
                    'title': _todoSuggestion,
                    'time': '시간 미정', // 또는 추천 시간 넣을 수 있으면 넣기
                  });

                  setState(() => _showPopup = false);
                },
                onEdit: () {
                  setState(() => _showPopup = false); // 팝업 먼저 닫고

                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    builder: (context) => AddScheduleBottomScreen(
                      onScheduleAdded: (updatedSchedule) {
                        // ✅ 수정된 일정 저장 처리
                        _addTodoAndCalendar({
                          'title': updatedSchedule['title'] ?? _todoSuggestion,
                          'time': updatedSchedule['time'] ?? '시간 미정',
                        });
                      },
                    ),
                  );
                },
                onDismiss: () => setState(() => _showPopup = false),
              ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Palette.mainRed,
        unselectedItemColor: Palette.greyText,
        onTap: (index) {
          if (index == 3) return; // 현재 화면
          
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const CalendarScreen(),
                direction: SlideDirection.right,
              ),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const TodoPage(),
                direction: SlideDirection.right,
              ),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const HomePage(),
                direction: SlideDirection.right,
              ),
            );
          } else if (index == 4) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const SettingsScreen(),
                direction: SlideDirection.left,
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.check_box), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
      ),
    );
  }
}

