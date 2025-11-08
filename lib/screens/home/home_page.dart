import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../utils/page_transitions.dart';
import '../todo/todo_page.dart';
import '../calendar/calendar_screen.dart';
import '../settings/settings_screen.dart';
import '../diary/diary_point_confirm_screen.dart';
import '../counselor/counselor_selection_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 2;
  final double _progress = 0.7; // 70% 진행률

  void _onItemTapped(int index) {
    if (index == _currentIndex) return; // 같은 탭이면 무시
    
    // 왼쪽으로 이동하는 경우 (인덱스가 작아질 때)
    final isMovingLeft = index < _currentIndex;
    
    if (index == 0) {
      // 캘린더 아이콘 클릭 시
      Navigator.pushReplacement(
        context,
        SlidePageRoute(
          page: const CalendarScreen(),
          direction: isMovingLeft ? SlideDirection.right : SlideDirection.left,
        ),
      );
    } else if (index == 1) {
      // 체크 아이콘 (To-do 페이지) 클릭 시
      Navigator.pushReplacement(
        context,
        SlidePageRoute(
          page: const TodoPage(),
          direction: isMovingLeft ? SlideDirection.right : SlideDirection.left,
        ),
      );
    } else if (index == 2) {
      // 홈은 현재 화면이므로 아무것도 안 함
      setState(() {
        _currentIndex = index;
      });
    } else if (index == 3) {
      // 검색 아이콘 (AI 상담창) 클릭 시
      Navigator.pushReplacement(
        context,
        SlidePageRoute(
          page: const CounselorSelectionPage(),
          direction: isMovingLeft ? SlideDirection.right : SlideDirection.left,
        ),
      );
    } else if (index == 4) {
      // 사람 아이콘 (설정 페이지) 클릭 시
      Navigator.pushReplacement(
        context,
        SlidePageRoute(
          page: const SettingsScreen(),
          direction: isMovingLeft ? SlideDirection.right : SlideDirection.left,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.background,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Palette.mainRed,
        unselectedItemColor: Palette.greyText,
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderSection(),
              const SizedBox(height: 24),
              _buildProgressRing(),
              const SizedBox(height: 16),
              _buildRecommendationBanner(),
              const SizedBox(height: 24),
              _buildContentCards(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '아이와 함께하는 오늘',
          style: TextStyle(
            fontFamily: AppFonts.primaryFont,
            fontSize: 16,
            fontWeight: FontWeight.w300,
            color: Palette.black,
          ),
        ),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Palette.black,
            ),
            children: [
              const TextSpan(text: '사랑둥이와 함께한지 '),
              TextSpan(
                text: '+378일',
                style: const TextStyle(
                  color: Palette.mainRed,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressRing() {
    return Center(
      child: Column(
        children: [
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 배경 링
                CustomPaint(
                  size: const Size(200, 200),
                  painter: _ProgressRingPainter(
                    progress: 1.0,
                    color: const Color(0xFFFFE8E8),
                    strokeWidth: 16,
                  ),
                ),
                // 진행률 링
                CustomPaint(
                  size: const Size(200, 200),
                  painter: _ProgressRingPainter(
                    progress: _progress,
                    color: const Color(0xFFFFB3B3),
                    strokeWidth: 16,
                  ),
                ),
                // 중앙 식물 이미지
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.transparent,
                  ),
                  child: Image.asset(
                    'assets/images/plant.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '루틴 진행률 ${(_progress * 100).toInt()}%',
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Palette.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wb_sunny,
            color: Color(0xFFFFC107),
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '오늘은 햇살이 좋아요 ☀️ 15분 산책을 추천해요',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 14,
                color: Palette.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentCards() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildScheduleCard(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildDiaryCard(),
        ),
      ],
    );
  }

  Widget _buildScheduleCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '오늘의 일정',
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Palette.black,
            ),
          ),
          const SizedBox(height: 12),
          _buildScheduleItem('07:00', '기상', false),
          const SizedBox(height: 8),
          _buildScheduleItem('09:30', '산책', true),
          const SizedBox(height: 8),
          _buildScheduleItem('12:00', '점심', false),
          const SizedBox(height: 8),
          _buildScheduleItem('15:00', '낮잠', false),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                SlidePageRoute(
                  page: const CalendarScreen(),
                  direction: SlideDirection.left,
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '전체 보기',
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 12,
                      color: const Color(0xFF1976D2),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward,
                    size: 14,
                    color: Color(0xFF1976D2),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleItem(String time, String content, bool isHighlighted) {
    return Row(
      children: [
        Text(
          time,
          style: TextStyle(
            fontFamily: AppFonts.primaryFont,
            fontSize: 12,
            color: isHighlighted ? Palette.mainRed : Palette.black,
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            children: [
              Text(
                content,
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 12,
                  color: isHighlighted ? Palette.mainRed : Palette.black,
                  fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              if (isHighlighted) ...[
                const SizedBox(width: 4),
                const Icon(
                  Icons.wb_sunny,
                  size: 14,
                  color: Color(0xFFFFC107),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDiaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AI 일기',
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Palette.black,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '오늘은 낮잠을 1.5h 자며\n안정적인 하루를 보냈어요.\n저녁엔 짧은 독서 1권 추천 📖',
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 12,
              color: Palette.black,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                FadePageRoute(page: const DiaryPointConfirmScreen()),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: Palette.mainRed,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '만들러 가기',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  _ProgressRingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // 시작 각도는 위쪽 (-90도)
    final startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}