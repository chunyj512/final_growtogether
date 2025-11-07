import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/palette.dart';
import '../theme/fonts.dart';
import '../utils/page_transitions.dart';
import '../repos/todo_ai_repo.dart';
import '../repos/todo_repo.dart';
import '../repos/event_repo.dart';
import '../repos/user_repo.dart';
import 'home_page.dart';
import 'calendar_screen.dart';
import 'todo_page.dart';
import 'settings_screen.dart';

class TodoAiPage extends StatefulWidget {
  const TodoAiPage({super.key});

  @override
  State<TodoAiPage> createState() => _TodoAiPageState();
}

class _TodoAiPageState extends State<TodoAiPage> {
  final TextEditingController _controller = TextEditingController();
  final TodoAiRepo _todoAiRepo = TodoAiRepo();
  final TodoRepo _todoRepo = TodoRepo();
  final EventRepo _eventRepo = EventRepo();
  final UserRepo _userRepo = UserRepo();

  bool _showSuggestion = false;
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _recommendation;

  Future<void> _onSubmit() async {
    final task = _controller.text.trim();
    if (task.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _showSuggestion = false;
      _recommendation = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('로그인이 필요합니다.');
      }

      final today = DateTime.now();

      // 1. 내 일정 가져오기
      final myEvents = await _eventRepo.dayEvents(user.uid, today);
      final mySchedule = myEvents.map((e) => e.toJson()).toList();

      // 2. 내 이름 가져오기
      final myUserDoc = await _userRepo.userDoc(user.uid);
      final myData = myUserDoc.data() as Map<String, dynamic>?;
      final myName = myData?['name']?.toString() ?? '나';

      // 3. 파트너 정보 가져오기
      String? partnerUid = myData?['spouseUid']?.toString();
      List<Map<String, dynamic>> partnerSchedule = [];
      String partnerName = '파트너';

      if (partnerUid != null && partnerUid.isNotEmpty) {
        // 파트너 일정 가져오기
        final partnerEvents = await _eventRepo.dayEvents(partnerUid, today);
        partnerSchedule = partnerEvents.map((e) => e.toJson()).toList();

        // 파트너 이름 가져오기
        final partnerUserDoc = await _userRepo.userDoc(partnerUid);
        final partnerData = partnerUserDoc.data() as Map<String, dynamic>?;
        partnerName = partnerData?['name']?.toString() ?? '파트너';
      }

      // 4. AI 추천 받기
      final recommendation = await _todoAiRepo.recommendTodo(
        task: task,
        mySchedule: mySchedule,
        myName: myName,
        partnerSchedule: partnerSchedule,
        partnerName: partnerName,
      );

      setState(() {
        _recommendation = recommendation;
        _showSuggestion = true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = '추천을 받는 중 오류가 발생했습니다: ${e.toString()}';
        _isLoading = false;
      });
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
                ),
              ),


              const SizedBox(height: 24),

              // 로딩 상태
              if (_isLoading) ...[
                const Center(
                  child: CircularProgressIndicator(
                    color: Palette.mainRed,
                  ),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'AI가 최적의 시간을 추천하고 있어요...',
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 14,
                      color: Palette.greyText,
                    ),
                  ),
                ),
              ],

              // 에러 메시지
              if (_errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red[200]!),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.mainRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('다시 시도'),
                ),
              ],

              // AI 추천 결과
              if (_showSuggestion && _recommendation != null) ...[
                Text(
                  'AI가 추천해요!',
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: Palette.greyText,
                  ),
                ),
                const SizedBox(height: 12),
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
                      Row(
                        children: [
                          const Icon(Icons.lightbulb_outline, color: Palette.greyText),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _recommendation!['reason']?.toString() ?? '추천 이유',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w100,
                                color: Palette.greyText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: Palette.greyBorder),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            _formatTime(_recommendation!['time']?.toString() ?? '08:00'),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.person, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            _getAssignedToName(_recommendation!['assignedTo']?.toString() ?? 'me'),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w100),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 선택 버튼 3개
                ElevatedButton(
                  onPressed: () => _handleAccept(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.mainRed,
                    foregroundColor: Palette.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('이렇게 할래요'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => _handleEdit(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.lightRed,
                    foregroundColor: Palette.mainRed,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('조금 수정할게요'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => _handleManual(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.greyBackground,
                    foregroundColor: Palette.greyText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('제가 직접할래요'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(String timeStr) {
    try {
      final parts = timeStr.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        final now = DateTime.now();
        final dateTime = DateTime(now.year, now.month, now.day, hour, minute);
        
        // 날짜 포맷팅
        final month = dateTime.month;
        final day = dateTime.day;
        final weekdays = ['월', '화', '수', '목', '금', '토', '일'];
        final weekday = weekdays[dateTime.weekday - 1];
        
        // 시간 포맷팅
        String minuteStr = minute.toString().padLeft(2, '0');
        String period = hour < 12 ? '오전' : '오후';
        int displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
        
        return '$month월 $day일 ($weekday) $period $displayHour시 $minuteStr분';
      }
    } catch (e) {
      // 파싱 실패 시 원본 반환
    }
    return timeStr;
  }

  String _getAssignedToName(String assignedTo) {
    if (assignedTo == 'partner') {
      // 파트너 이름은 나중에 동적으로 가져올 수 있지만, 일단 기본값 사용
      return '파트너';
    }
    return '나';
  }

  Future<void> _handleAccept() async {
    if (_recommendation == null) return;

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('로그인이 필요합니다.');
      }

      final task = _controller.text.trim();
      if (task.isEmpty) {
        throw Exception('작업 내용이 없습니다.');
      }

      // 시간 파싱
      final timeStr = _recommendation!['time']?.toString() ?? '08:00';
      final parts = timeStr.split(':');
      final hour = parts.length >= 2 ? int.parse(parts[0]) : 8;
      final minute = parts.length >= 2 ? int.parse(parts[1]) : 0;

      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day, hour, minute);
      final end = start.add(const Duration(hours: 1));

      // 담당자 UID 가져오기
      String assignedToUid = user.uid;
      if (_recommendation!['assignedTo']?.toString() == 'partner') {
        final myUserDoc = await _userRepo.userDoc(user.uid);
        final myData = myUserDoc.data() as Map<String, dynamic>?;
        final partnerUid = myData?['spouseUid']?.toString();
        if (partnerUid != null && partnerUid.isNotEmpty) {
          assignedToUid = partnerUid;
        }
      }

      // 저장
      await _todoRepo.saveTodo(
        title: task,
        start: start,
        end: end,
        assignedToUid: assignedToUid,
      );

      // 성공 메시지
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('일정이 저장되었습니다!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('저장 중 오류가 발생했습니다: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handleEdit() {
    // TODO: 시간/담당자 수정 UI 구현
    // 현재는 간단한 다이얼로그로 대체
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('수정 기능'),
        content: const Text('시간과 담당자를 수정하는 기능은 곧 추가될 예정입니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  void _handleManual() {
    // TODO: 직접 입력 화면으로 이동
    // 현재는 간단한 메시지로 대체
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('직접 입력'),
        content: const Text('직접 입력 기능은 곧 추가될 예정입니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }
}