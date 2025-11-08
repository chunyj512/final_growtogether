import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../utils/page_transitions.dart';
import '../home/home_page.dart';
import '../calendar/calendar_screen.dart';
import 'todo_page.dart';
import '../settings/settings_screen.dart';
import '../../repos/todo_ai_repo.dart';
import '../../providers/todo_provider.dart';
import '../../providers/calendar_provider.dart';
import 'task_detail_page.dart';

class TodoAiPage extends StatefulWidget {
  const TodoAiPage({super.key});

  @override
  State<TodoAiPage> createState() => _TodoAiPageState();
}

class _TodoAiPageState extends State<TodoAiPage> {
  final TextEditingController _controller = TextEditingController();
  final TodoAiRepo _todoAiRepo = TodoAiRepo();
  bool _isLoading = false;
  String? _errorMessage;
  String? _enteredTask; // 입력된 계획 저장
  TimeOfDay? _selectedTime; // 선택된 시간

  void _onSubmit() {
    final task = _controller.text.trim();
    if (task.isEmpty) return;

    setState(() {
      _enteredTask = task;
      _errorMessage = null;
    });
  }

  Future<void> _pickTime() async {
    final initialTime = _selectedTime ?? TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      initialEntryMode: TimePickerEntryMode.dial,
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  String _formatSelectedTime(BuildContext context) {
    if (_selectedTime == null) return '시간 미정';
    final localizations = MaterialLocalizations.of(context);
    return localizations.formatTimeOfDay(
      _selectedTime!,
      alwaysUse24HourFormat: true,
    );
  }

  DateTime _buildEventDateTime() {
    final now = DateTime.now();
    if (_selectedTime == null) {
      return now;
    }
    return DateTime(
      now.year,
      now.month,
      now.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
  }

  void _resetInput() {
    _controller.clear();
    setState(() {
      _enteredTask = null;
      _selectedTime = null;
      _errorMessage = null;
    });
  }

  void _addTaskDirectly(String task) {
    final timeLabel = _formatSelectedTime(context);
    final eventDate = _buildEventDateTime();

    // TodoProvider에 추가 (설명 없이)
    context.read<TodoProvider>().addTodo({
      'title': task,
      'time': timeLabel,
    });
    
    // CalendarProvider에 추가
    context.read<CalendarProvider>().addEvent(
      CalendarEvent(
        title: task,
        date: eventDate,
      ),
    );
    
    // 성공 메시지 표시 후 돌아가기
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('계획이 추가되었어요!'),
        backgroundColor: Palette.mainRed,
        duration: Duration(seconds: 2),
      ),
    );

    _resetInput();
    
    Navigator.pop(context);
  }

  Future<void> _showAiExplanation(String task) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('📝 [TodoAiPage] AI 설명 생성 시작: $task');
      final details = await _todoAiRepo.explainTaskDetailed(task: task);
      print('✅ [TodoAiPage] AI 설명 받음: ${details.keys}');
      
      setState(() {
        _isLoading = false;
      });
      
      // 상세 설명 페이지로 이동
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TaskDetailPage(
              taskTitle: task,
              details: details,
            ),
          ),
        ).then((shouldAdd) {
          // 상세 페이지에서 계획 추가를 선택했을 경우
          if (shouldAdd == true && mounted) {
            _addTaskWithDetails(task, details);
          }
        });
      }
    } catch (e, stackTrace) {
      print('❌ [TodoAiPage] 에러 발생: $e');
      print('📚 스택 트레이스: $stackTrace');
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _addTaskWithDetails(String task, Map<String, dynamic> details) {
    final timeLabel = _formatSelectedTime(context);
    final eventDate = _buildEventDateTime();

    // TodoProvider에 추가 (설명 포함)
    context.read<TodoProvider>().addTodo({
      'title': task,
      'time': timeLabel,
      'details': details, // AI 설명 데이터 저장
    });
    
    // CalendarProvider에 추가
    context.read<CalendarProvider>().addEvent(
      CalendarEvent(
        title: task,
        date: eventDate,
      ),
    );
    
    // 성공 메시지 표시
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('계획이 추가되었어요!'),
        backgroundColor: Palette.mainRed,
        duration: Duration(seconds: 2),
      ),
    );

    _resetInput();
    
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.background,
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 뒤로가기
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12), // <- 변경됨
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.arrow_back_ios_new, size: 18, color: Palette.mainRed),
                ),
              ),
              const SizedBox(height: 24),

              // 제목
              Center(
                child: Text(
                  '새로운 작업을 추가해봐요!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w300,
                    fontFamily: AppFonts.primaryFont,
                    color: Palette.mainRed,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 부제목
              Text(
                '무엇을 할까요?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppFonts.primaryFont,
                  color: Palette.black,
                ),
              ),
              const SizedBox(height: 16),

              // 입력창
              Container(
                margin: const EdgeInsets.only(bottom: 8), // 그림자 공간 확보
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,      // 더 진한 그림자
                      blurRadius: 8,              // 퍼짐 정도
                      offset: Offset(0, 4),       // 수직 그림자
                    ),
                  ],
                ),
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: '할 일을 적어봐요!',
                    hintStyle: TextStyle(
                      color: Palette.greyText,
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    isDense: true,
                    contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    // fillColor: Colors.white,  <-- 이거 빼도 됨 (Container가 이미 white)
                    filled: false, // TextField 자체 배경 제거
                  ),
                  onSubmitted: (_) => _onSubmit(),
                  enabled: !_isLoading,
                ),
              ),

              const SizedBox(height: 24),

              // 계획 입력 후 선택 옵션
              if (_enteredTask != null && !_isLoading) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '계획: $_enteredTask',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          fontFamily: AppFonts.primaryFont,
                          color: Palette.black,
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _pickTime,
                        icon: const Icon(Icons.access_time, color: Palette.mainRed),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Palette.mainRed),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        label: Text(
                          _selectedTime == null
                              ? '시간 선택'
                              : '선택한 시간: ${_formatSelectedTime(context)}',
                          style: TextStyle(
                            fontFamily: AppFonts.primaryFont,
                            fontSize: 14,
                            color: Palette.mainRed,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _addTaskDirectly(_enteredTask!),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Palette.greyBackground,
                                foregroundColor: Palette.greyText,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                minimumSize: const Size.fromHeight(48),
                              ),
                              child: const Text('일반 일정 추가'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _showAiExplanation(_enteredTask!),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Palette.mainRed,
                                foregroundColor: Palette.background,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                minimumSize: const Size.fromHeight(48),
                              ),
                              child: const Text('AI 설명 보기'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _controller.clear();
                      _enteredTask = null;
                      _selectedTime = null;
                      _errorMessage = null;
                    });
                  },
                  child: Text(
                    '다시 입력하기',
                    style: TextStyle(
                      color: Palette.greyText,
                      fontFamily: AppFonts.primaryFont,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // 로딩 상태
              if (_isLoading) ...[
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        CircularProgressIndicator(color: Palette.mainRed),
                        const SizedBox(height: 16),
                        Text(
                          'AI가 계획을 분석하고 있어요...',
                          style: TextStyle(
                            fontFamily: AppFonts.primaryFont,
                            fontSize: 14,
                            color: Palette.greyText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // 에러 메시지
              if (_errorMessage != null && !_isLoading) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade700),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.red.shade700,
                            fontFamily: AppFonts.primaryFont,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

  

  
