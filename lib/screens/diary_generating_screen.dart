import 'package:flutter/material.dart';
import 'dart:async';
import '../theme/palette.dart';
import '../theme/fonts.dart';
import '../utils/page_transitions.dart';
import 'diary_preview_screen.dart';

class DiaryGeneratingScreen extends StatefulWidget {
  final List<Map<String, dynamic>> selectedActivities;
  final String additionalNote;
  final List<String> selectedTags;

  const DiaryGeneratingScreen({
    super.key,
    required this.selectedActivities,
    required this.additionalNote,
    required this.selectedTags,
  });

  @override
  State<DiaryGeneratingScreen> createState() => _DiaryGeneratingScreenState();
}

class _DiaryGeneratingScreenState extends State<DiaryGeneratingScreen> {
  @override
  void initState() {
    super.initState();
    // 3초 후 자동으로 다음 화면으로 이동
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          FadePageRoute(
            page: DiaryPreviewScreen(
              selectedActivities: widget.selectedActivities,
              additionalNote: widget.additionalNote,
              selectedTags: widget.selectedTags,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AI 일기 생성 중입니다...',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Palette.mainRed,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '오늘의 기록을 바탕으로 아이의 하루를 정리하고 있어요.',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 14,
                  color: Palette.greyText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '성장 의미 + 내일 조언이 포함돼요.',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 14,
                  color: Palette.greyText,
                ),
              ),
              const SizedBox(height: 32),
              // 콘텐츠 카드
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '일기에는 이런 내용이 들어가요',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Palette.black,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildContentItem(
                      icon: Icons.wb_sunny,
                      text: '오늘의 루틴 요약 (기상·식사·놀이·휴식)',
                    ),
                    const SizedBox(height: 16),
                    _buildContentItem(
                      icon: Icons.chat_bubble_outline,
                      text: '메모 키워드 분석 (행복, 성취, 피곤 등)',
                    ),
                    const SizedBox(height: 16),
                    _buildContentItem(
                      icon: Icons.camera_alt_outlined,
                      text: '사진/메모 연동 (선택)',
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // 하단 버튼
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.auto_awesome, color: Palette.mainRed, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'AI가 성장 포인트를 찾아 정리해요',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 14,
                        color: Palette.mainRed,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContentItem({required IconData icon, required String text}) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: Palette.mainRed,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Icon(icon, size: 20, color: Palette.greyText),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 14,
              color: Palette.greyText,
            ),
          ),
        ),
      ],
    );
  }
}

