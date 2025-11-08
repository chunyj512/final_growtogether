import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../utils/page_transitions.dart';
import '../home/home_page.dart';
import '../calendar/calendar_screen.dart';
import 'todo_page.dart';
import '../settings/settings_screen.dart';
import '../../repos/todo_ai_repo.dart';
import '../../repos/routine_repo.dart';
import '../../providers/todo_provider.dart';
import 'task_detail_page.dart';
import 'package:intl/intl.dart';

class TodoAiPage extends StatefulWidget {
  const TodoAiPage({super.key});

  @override
  State<TodoAiPage> createState() => _TodoAiPageState();
}

class _TodoAiPageState extends State<TodoAiPage> {
  final TextEditingController _controller = TextEditingController();
  final TodoAiRepo _todoAiRepo = TodoAiRepo();
  final RoutineRepo _routineRepo = RoutineRepo();
  bool _isLoading = false;
  bool _isAdding = false; // 일정 추가 중 로딩 상태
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

  /// 시간 문자열을 분으로 변환
  int _timeToMinutes(String timeStr) {
    final match = RegExp(r'(\d{1,2})[:시](\d{1,2})?').firstMatch(timeStr);
    if (match == null) return 0;
    final hour = int.tryParse(match.group(1) ?? '') ?? 0;
    final minute = int.tryParse(match.group(2) ?? '') ?? 0;
    return hour * 60 + minute;
  }

  /// 비어있는 시간대 가져오기
  Future<List<TimeOfDay>> _getAvailableTimeSlots() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    try {
      final now = DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(now);
      
      // 오늘의 루틴 가져오기
      final routineData = await _routineRepo.getRoutineRecommendation(
        childId: user.uid,
        date: dateStr,
      );

      // 사용 중인 시간대 추출
      Set<int> usedMinutes = {};
      if (routineData != null && routineData['items'] != null) {
        final items = routineData['items'] as List<dynamic>;
        for (var item in items) {
          final timeStr = (item['time'] ?? '').toString();
          if (timeStr.isNotEmpty) {
            final minutes = _timeToMinutes(timeStr);
            if (minutes > 0) {
              usedMinutes.add(minutes);
            }
          }
        }
      }

      // 비어있는 시간대 생성 (오전 6시부터 오후 10시까지, 30분 단위)
      List<TimeOfDay> availableSlots = [];
      final nowMinutes = now.hour * 60 + now.minute;
      
      for (int hour = 6; hour < 22; hour++) {
        for (int minute = 0; minute < 60; minute += 30) {
          final slotMinutes = hour * 60 + minute;
          // 현재 시간 이후의 시간대만 추천
          if (slotMinutes > nowMinutes && !usedMinutes.contains(slotMinutes)) {
            availableSlots.add(TimeOfDay(hour: hour, minute: minute));
          }
        }
      }

      // 최대 10개만 반환
      return availableSlots.take(10).toList();
    } catch (e) {
      print('❌ [TodoAiPage] 비어있는 시간대 가져오기 실패: $e');
      return [];
    }
  }

  /// 시간 선택 모달 표시 (비어있는 시간대 추천)
  Future<void> _pickTime() async {
    // 비어있는 시간대 가져오기
    final availableSlots = await _getAvailableTimeSlots();
    
    if (availableSlots.isEmpty) {
      // 비어있는 시간대가 없으면 기본 시간 선택기 사용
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
      return;
    }

    // 비어있는 시간대 선택 모달 표시
    final picked = await showModalBottomSheet<TimeOfDay>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '비어있는 시간대 선택',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: AppFonts.primaryFont,
                color: Palette.black,
              ),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.5,
                ),
                itemCount: availableSlots.length,
                itemBuilder: (context, index) {
                  final slot = availableSlots[index];
                  final isSelected = _selectedTime != null &&
                      _selectedTime!.hour == slot.hour &&
                      _selectedTime!.minute == slot.minute;
                  
                  return GestureDetector(
                    onTap: () => Navigator.pop(context, slot),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Palette.mainRed
                            : Palette.greyBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Palette.mainRed
                              : Palette.greyBorder,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${slot.hour.toString().padLeft(2, '0')}:${slot.minute.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            fontFamily: AppFonts.primaryFont,
                            color: isSelected ? Colors.white : Palette.black,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      // 직접 시간 입력 옵션
                      Navigator.pop(context);
                      _pickTimeDirectly();
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Palette.mainRed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      '직접 입력',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 14,
                        color: Palette.mainRed,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.greyBackground,
                      foregroundColor: Palette.greyText,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      '취소',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  /// 직접 시간 입력
  Future<void> _pickTimeDirectly() async {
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

  Future<void> _addTaskDirectly(String task) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('로그인이 필요합니다.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isAdding = true;
    });

    try {
      final timeLabel = _formatSelectedTime(context);
      final eventDate = _buildEventDateTime();
      final dateStr = DateFormat('yyyy-MM-dd').format(eventDate);
      
      // 시간을 HH:mm 형식으로 변환
      String timeStr = timeLabel;
      if (_selectedTime != null) {
        timeStr = '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';
      } else {
        // 시간이 없으면 현재 시간으로 설정
        final now = DateTime.now();
        timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      }

      // routine_recommendations에 추가
      await _routineRepo.addManualRoutineItem(
        childId: user.uid,
        date: dateStr,
        time: timeStr,
        activity: task,
        tip: '',
      );

      // TodoProvider 새로고침
      final todoProvider = context.read<TodoProvider>();
      await todoProvider.loadRoutineRecommendation(
        childId: user.uid,
        date: dateStr,
      );
      
      // 성공 메시지 표시 후 돌아가기
      if (mounted) {
        setState(() {
          _isAdding = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('계획이 추가되었어요!'),
            backgroundColor: Palette.mainRed,
            duration: Duration(seconds: 2),
          ),
        );

        _resetInput();
        Navigator.pop(context);
      }
    } catch (e) {
      print('❌ [TodoAiPage] 일정 추가 실패: $e');
      if (mounted) {
        setState(() {
          _isAdding = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('저장 실패: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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

  Future<void> _addTaskWithDetails(String task, Map<String, dynamic> details) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('로그인이 필요합니다.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isAdding = true;
    });

    try {
      final timeLabel = _formatSelectedTime(context);
      final eventDate = _buildEventDateTime();
      final dateStr = DateFormat('yyyy-MM-dd').format(eventDate);
      
      // 시간을 HH:mm 형식으로 변환
      String timeStr = timeLabel;
      if (_selectedTime != null) {
        timeStr = '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';
      } else {
        // 시간이 없으면 현재 시간으로 설정
        final now = DateTime.now();
        timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      }

      final tip = details['description'] as String? ?? '';

      // routine_recommendations에 추가
      await _routineRepo.addManualRoutineItem(
        childId: user.uid,
        date: dateStr,
        time: timeStr,
        activity: task,
        tip: tip,
      );

      // TodoProvider 새로고침
      final todoProvider = context.read<TodoProvider>();
      await todoProvider.loadRoutineRecommendation(
        childId: user.uid,
        date: dateStr,
      );
      
      // 성공 메시지 표시
      if (mounted) {
        setState(() {
          _isAdding = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('계획이 추가되었어요!'),
            backgroundColor: Palette.mainRed,
            duration: Duration(seconds: 2),
          ),
        );

        _resetInput();
        Navigator.pop(context);
      }
    } catch (e) {
      print('❌ [TodoAiPage] 일정 추가 실패: $e');
      if (mounted) {
        setState(() {
          _isAdding = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('저장 실패: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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
              if (_enteredTask != null && !_isLoading && !_isAdding) ...[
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
                              onPressed: _isAdding ? null : () => _addTaskDirectly(_enteredTask!),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Palette.greyBackground,
                                foregroundColor: Palette.greyText,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                minimumSize: const Size.fromHeight(48),
                              ),
                              child: _isAdding
                                  ? Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(Palette.greyText),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Text('추가 중...'),
                                      ],
                                    )
                                  : const Text('일반 일정 추가'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isLoading || _isAdding ? null : () => _showAiExplanation(_enteredTask!),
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

              // 일정 추가 중 로딩 상태
              if (_isAdding) ...[
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        CircularProgressIndicator(color: Palette.mainRed),
                        const SizedBox(height: 16),
                        Text(
                          '일정을 추가하고 있어요...',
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

  

  
