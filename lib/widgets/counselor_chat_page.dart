import 'package:flutter/material.dart';
import 'package:growtogether/services/gpt_service.dart';
import 'package:growtogether/theme/palette.dart';
import 'package:growtogether/widgets/todo_recommend_popup.dart';
import 'package:provider/provider.dart';
import 'package:growtogether/providers/todo_provider.dart';
import 'package:growtogether/utils/gpt_utils.dart';
import 'package:growtogether/screens/calendar/add_schedule_bottom_screen.dart';
import 'package:growtogether/screens/home/home_page.dart';
import 'package:growtogether/screens/calendar/calendar_screen.dart';
import 'package:growtogether/screens/todo/todo_page.dart';
import 'package:growtogether/screens/settings/settings_screen.dart';
import 'package:growtogether/utils/page_transitions.dart';
import 'package:growtogether/repos/todo_ai_repo.dart';
import 'package:growtogether/repos/routine_repo.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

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
  final ScrollController _scrollController = ScrollController();

  bool _showPopup = false;
  String _todoSuggestion = "";
  bool _isLoading = false;
  final TodoAiRepo _todoAiRepo = TodoAiRepo();
  final RoutineRepo _routineRepo = RoutineRepo();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final question = _controller.text.trim();
    if (question.isEmpty || _isLoading) return;

    setState(() {
      _chatHistory.add({'role': 'user', 'message': question});
      _controller.clear();
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final messages = _buildMessagesForGPT(widget.systemPrompt);
      final result = await GptService().getAnswerFromMessages(messages);

      setState(() {
        _chatHistory.add({'role': 'assistant', 'message': result});
        _isLoading = false;
      });
      _scrollToBottom();

      final actions = extractRecommendedActions(result);
      if (actions.isNotEmpty) {
        setState(() {
          _todoSuggestion = actions.first;
          _showPopup = true;
        });
      }
    } catch (e) {
      setState(() {
        _chatHistory.add({
          'role': 'assistant',
          'message': '죄송해요, 오류가 발생했어요: ${e.toString().replaceAll('Exception: ', '')}',
        });
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  /// 시간 문자열을 DateTime으로 파싱
  /// "HH:mm - HH:mm" 또는 "HH:mm" 형식 지원
  DateTime? _parseTimeString(String timeStr, {bool isStart = true}) {
    if (timeStr == '시간 미정') return null;
    
    try {
      // "HH:mm - HH:mm" 형식 파싱
      if (timeStr.contains(' - ')) {
        final parts = timeStr.split(' - ');
        final timePart = isStart ? parts[0].trim() : parts[1].trim();
        return _parseSingleTime(timePart);
      } else {
        // "HH:mm" 형식 파싱
        return _parseSingleTime(timeStr);
      }
    } catch (e) {
      print('시간 파싱 실패: $e');
      return null;
    }
  }

  /// 단일 시간 문자열을 DateTime으로 변환
  DateTime _parseSingleTime(String timeStr) {
    final parts = timeStr.split(':');
    if (parts.length != 2) return DateTime.now();
    
    final hour = int.tryParse(parts[0]) ?? DateTime.now().hour;
    final minute = int.tryParse(parts[1]) ?? 0;
    
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  Future<void> _addTodoAndCalendar(Map<String, String> todo) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('로그인이 필요합니다.')),
      );
      return;
    }

    final title = todo['title'] ?? '제목 없음';
    final timeStr = todo['time'] ?? '시간 미정';
    final description = todo['description'] ?? '';
    
    // 시간 파싱
    final startTime = _parseTimeString(timeStr, isStart: true);
    
    // 기본 시간 설정 (시간이 없으면 현재 시간으로 설정)
    final now = DateTime.now();
    final defaultStart = startTime ?? now;
    final dateStr = DateFormat('yyyy-MM-dd').format(defaultStart);
    
    // 시간을 HH:mm 형식으로 변환
    String formattedTime = timeStr;
    if (startTime != null) {
      formattedTime = '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
    } else if (timeStr == '시간 미정') {
      formattedTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    }

    try {
      // routine_recommendations에 추가
      await _routineRepo.addManualRoutineItem(
        childId: user.uid,
        date: dateStr,
        time: formattedTime,
        activity: title,
        tip: description,
      );

      // TodoProvider 새로고침
      final todoProvider = context.read<TodoProvider>();
      await todoProvider.loadRoutineRecommendation(
        childId: user.uid,
        date: dateStr,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('일정이 추가되었어요!'),
          backgroundColor: Palette.mainRed,
        ),
      );
    } catch (e) {
      print('❌ [CounselorChatPage] 일정 추가 실패: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('일정 추가에 실패했습니다: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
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
                    controller: _scrollController,
                    padding: EdgeInsets.only(
                      left: 8.0,
                      right: 8.0,
                      bottom: _showPopup ? 180 : 16.0, // 팝업이 나타날 때 하단 패딩 추가
                    ),
                    itemCount: _chatHistory.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _chatHistory.length && _isLoading) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12.0),
                            padding: const EdgeInsets.all(12.0),
                            decoration: BoxDecoration(
                              color: widget.themeColor,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                                SizedBox(width: 8),
                                Text('답변을 준비하고 있어요...', style: TextStyle(fontSize: 15)),
                              ],
                            ),
                          ),
                        );
                      }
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
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Palette.mainRed,
                                ),
                              )
                            : const Icon(Icons.send, color: Palette.mainRed),
                        onPressed: _isLoading ? null : _sendMessage,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // 🟡 추천 일정 팝업 (입력창 위에 표시)
            if (_showPopup)
              Positioned(
                bottom: MediaQuery.of(context).padding.bottom + 120, // 입력창 높이(약 60) + 여유 공간(60)
                right: 20,
                child: TodoRecommendPopup(
                  recommendationText: _todoSuggestion,
                  onAdd: () async {
                    // 팝업이 나타날 때 채팅 리스트 스크롤
                    _scrollToBottom();
                    
                    // AI 설명 생성
                    String? description;
                    try {
                      final details = await _todoAiRepo.explainTaskDetailed(
                        task: _todoSuggestion,
                      );
                      description = '${details['purpose']}\n\n${details['method']}';
                    } catch (e) {
                      print('설명 생성 실패: $e');
                    }

                    // 빈 시간대 추천 (오늘 날짜 기준)
                    final today = DateTime.now();
                    final dateStr = DateFormat('yyyy-MM-dd').format(today);
                    final user = FirebaseAuth.instance.currentUser;
                    
                    // routine_recommendations에서 오늘 일정 가져오기
                    List<String> existingTimes = [];
                    if (user != null) {
                      try {
                        final routineData = await _routineRepo.getRoutineRecommendation(
                          childId: user.uid,
                          date: dateStr,
                        );
                        if (routineData != null && routineData['items'] != null) {
                          final items = routineData['items'] as List<dynamic>;
                          existingTimes = items.map((item) {
                            final timeStr = (item['time'] ?? '').toString();
                            final match = RegExp(r'(\d{1,2})[:시](\d{1,2})?').firstMatch(timeStr);
                            if (match != null) {
                              final hour = int.tryParse(match.group(1) ?? '') ?? 0;
                              return hour.toString();
                            }
                            return '';
                          }).where((h) => h.isNotEmpty).toList();
                        }
                      } catch (e) {
                        print('일정 로드 실패: $e');
                      }
                    }
                    
                    // 간단한 시간 추천: 오전 10시 또는 오후 2시
                    TimeOfDay? suggestedStart;
                    TimeOfDay? suggestedEnd;
                    
                    // 오전 10시가 비어있으면 추천
                    final morningTime = TimeOfDay(hour: 10, minute: 0);
                    final hasMorningConflict = existingTimes.contains('10');
                    
                    if (!hasMorningConflict) {
                      suggestedStart = morningTime;
                      suggestedEnd = TimeOfDay(hour: 11, minute: 0);
                    } else {
                      // 오후 2시 추천
                      suggestedStart = TimeOfDay(hour: 14, minute: 0);
                      suggestedEnd = TimeOfDay(hour: 15, minute: 0);
                    }

                    setState(() => _showPopup = false);

                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (context) => AddScheduleBottomScreen(
                        initialTitle: _todoSuggestion,
                        initialDescription: description,
                        suggestedStartTime: suggestedStart,
                        suggestedEndTime: suggestedEnd,
                        onScheduleAdded: (schedule) {
                          _addTodoAndCalendar({
                            'title': schedule['title'] ?? _todoSuggestion,
                            'time': schedule['time'] ?? '시간 미정',
                            if (schedule['description'] != null)
                              'description': schedule['description']!,
                          });
                        },
                      ),
                    );
                  },
                  onEdit: () async {
                    setState(() => _showPopup = false);
                    _scrollToBottom();

                    // AI 설명 생성
                    String? description;
                    try {
                      final details = await _todoAiRepo.explainTaskDetailed(
                        task: _todoSuggestion,
                      );
                      description = '${details['purpose']}\n\n${details['method']}';
                    } catch (e) {
                      print('설명 생성 실패: $e');
                    }

                    // 빈 시간대 추천
                    final today = DateTime.now();
                    final dateStr = DateFormat('yyyy-MM-dd').format(today);
                    final user = FirebaseAuth.instance.currentUser;
                    
                    // routine_recommendations에서 오늘 일정 가져오기
                    List<String> existingTimes = [];
                    if (user != null) {
                      try {
                        final routineData = await _routineRepo.getRoutineRecommendation(
                          childId: user.uid,
                          date: dateStr,
                        );
                        if (routineData != null && routineData['items'] != null) {
                          final items = routineData['items'] as List<dynamic>;
                          existingTimes = items.map((item) {
                            final timeStr = (item['time'] ?? '').toString();
                            final match = RegExp(r'(\d{1,2})[:시](\d{1,2})?').firstMatch(timeStr);
                            if (match != null) {
                              final hour = int.tryParse(match.group(1) ?? '') ?? 0;
                              return hour.toString();
                            }
                            return '';
                          }).where((h) => h.isNotEmpty).toList();
                        }
                      } catch (e) {
                        print('일정 로드 실패: $e');
                      }
                    }
                    
                    TimeOfDay? suggestedStart;
                    TimeOfDay? suggestedEnd;
                    
                    final morningTime = TimeOfDay(hour: 10, minute: 0);
                    final hasMorningConflict = existingTimes.contains('10');
                    
                    if (!hasMorningConflict) {
                      suggestedStart = morningTime;
                      suggestedEnd = TimeOfDay(hour: 11, minute: 0);
                    } else {
                      suggestedStart = TimeOfDay(hour: 14, minute: 0);
                      suggestedEnd = TimeOfDay(hour: 15, minute: 0);
                    }

                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (context) => AddScheduleBottomScreen(
                        initialTitle: _todoSuggestion,
                        initialDescription: description,
                        suggestedStartTime: suggestedStart,
                        suggestedEndTime: suggestedEnd,
                        onScheduleAdded: (updatedSchedule) {
                          _addTodoAndCalendar({
                            'title': updatedSchedule['title'] ?? _todoSuggestion,
                            'time': updatedSchedule['time'] ?? '시간 미정',
                            if (updatedSchedule['description'] != null)
                              'description': updatedSchedule['description']!,
                          });
                        },
                      ),
                    );
                  },
                  onDismiss: () {
                    setState(() => _showPopup = false);
                    _scrollToBottom();
                  },
                ),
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

