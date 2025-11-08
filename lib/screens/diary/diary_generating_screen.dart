import 'package:flutter/material.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../utils/page_transitions.dart';
import '../../repos/diary_repo.dart';
import '../../providers/partner_provider.dart';
import 'diary_preview_screen.dart';

class DiaryGeneratingScreen extends StatefulWidget {
  final List<Map<String, dynamic>> selectedActivities;
  final String additionalNote;
  final List<String> selectedTags;
  final DateTime? selectedDate;

  const DiaryGeneratingScreen({
    super.key,
    required this.selectedActivities,
    required this.additionalNote,
    required this.selectedTags,
    this.selectedDate,
  });

  @override
  State<DiaryGeneratingScreen> createState() => _DiaryGeneratingScreenState();
}

class _DiaryGeneratingScreenState extends State<DiaryGeneratingScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _generateDiary();
  }

  Future<void> _generateDiary() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // 선택된 활동들에서 시간 추출
      final selectedTimes = widget.selectedActivities
          .map((activity) => activity['time'] as String?)
          .where((time) => time != null)
          .cast<String>()
          .toList();

      // 공유 childId 사용 (배우자 연동 시, 루틴 데이터 조회용)
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('로그인이 필요합니다.');
      }
      final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
      final childId = partnerProvider.sharedChildId ?? user.uid;
      final targetDate = widget.selectedDate ?? DateTime.now();
      final date = DateFormat('yyyy-MM-dd').format(targetDate);

      print('📝 [DiaryGeneratingScreen] 일기 생성 시작');
      print('   childId: $childId, date: $date (선택된 날짜: ${widget.selectedDate != null ? "있음" : "없음(오늘)"})');
      print('   selectedTimes: $selectedTimes');
      print('   userNote: ${widget.additionalNote}');
      print('   activities: ${widget.selectedActivities.length}개');

      final repo = DiaryRepo();
      final result = await repo.generateDiary(
        childId: childId,
        date: date,
        selectedTimes: selectedTimes.isNotEmpty ? selectedTimes : null,
        userNote: widget.additionalNote.isNotEmpty ? widget.additionalNote : null,
        activities: widget.selectedActivities.isNotEmpty ? widget.selectedActivities : null,
      );

      print('✅ [DiaryGeneratingScreen] 일기 생성 성공');

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        // 성공 시 미리보기 화면으로 이동
        Navigator.pushReplacement(
          context,
          FadePageRoute(
            page: DiaryPreviewScreen(
              selectedActivities: widget.selectedActivities,
              additionalNote: widget.additionalNote,
              selectedTags: widget.selectedTags,
              generatedDiary: result['preview'] as String? ?? '',
              pointsToUse: result['pointsToUse'] as int? ?? 30,
              selectedDate: widget.selectedDate,
            ),
          ),
        );
      }
    } catch (e) {
      print('❌ [DiaryGeneratingScreen] 일기 생성 실패: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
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
                _isLoading ? 'AI 일기 생성 중입니다...' : '일기 생성 실패',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Palette.mainRed,
                ),
              ),
              const SizedBox(height: 8),
              if (_isLoading) ...[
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
              ] else if (_errorMessage != null) ...[
                Text(
                  _errorMessage!,
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 14,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _generateDiary,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.mainRed,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      '다시 시도',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 32),
              if (_isLoading) ...[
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
                // 로딩 인디케이터
                Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Palette.mainRed),
                  ),
                ),
                const SizedBox(height: 24),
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

