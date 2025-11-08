import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../repos/diary_repo.dart';

class DiaryPreviewScreen extends StatefulWidget {
  final List<Map<String, dynamic>> selectedActivities;
  final String additionalNote;
  final List<String> selectedTags;
  final String generatedDiary;
  final int pointsToUse;

  const DiaryPreviewScreen({
    super.key,
    required this.selectedActivities,
    required this.additionalNote,
    required this.selectedTags,
    required this.generatedDiary,
    this.pointsToUse = 50,
  });

  @override
  State<DiaryPreviewScreen> createState() => _DiaryPreviewScreenState();
}

class _DiaryPreviewScreenState extends State<DiaryPreviewScreen> {
  int _regenerateCount = 0;
  final int _maxRegenerate = 3;
  bool _isRegenerating = false;
  bool _isSaving = false;
  String _currentDiary = '';
  int _currentPointsToUse = 50;
  final DiaryRepo _diaryRepo = DiaryRepo();

  @override
  void initState() {
    super.initState();
    _currentDiary = widget.generatedDiary;
    _currentPointsToUse = widget.pointsToUse;
  }

  Future<void> _saveDiary() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      // TODO: 실제 childId를 가져와야 함 (현재는 테스트용)
      const childId = 'test_child';
      final date = DateFormat('yyyy-MM-dd').format(DateTime.now());

      print('💾 [DiaryPreviewScreen] 일기 저장 시작');

      await _diaryRepo.saveDiary(
        childId: childId,
        date: date,
        content: _currentDiary,
        selectedActivities: widget.selectedActivities,
        additionalNote: widget.additionalNote,
        selectedTags: widget.selectedTags,
        pointsUsed: _currentPointsToUse,
      );

      print('✅ [DiaryPreviewScreen] 일기 저장 성공');

      if (mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('일기가 저장되었습니다.'),
            backgroundColor: Palette.mainRed,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('❌ [DiaryPreviewScreen] 일기 저장 실패: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('일기 저장 실패: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _regenerateDiary() async {
    if (_regenerateCount >= _maxRegenerate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('다시 생성은 최대 $_maxRegenerate번까지 가능합니다.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isRegenerating = true;
    });

    try {
      // 선택된 활동들에서 시간 추출
      final selectedTimes = widget.selectedActivities
          .map((activity) => activity['time'] as String?)
          .where((time) => time != null)
          .cast<String>()
          .toList();

      // TODO: 실제 childId를 가져와야 함 (현재는 테스트용)
      const childId = 'test_child';
      final date = DateFormat('yyyy-MM-dd').format(DateTime.now());

      print('🔄 [DiaryPreviewScreen] 일기 다시 생성 시작');

      final repo = DiaryRepo();
      final result = await repo.generateDiary(
        childId: childId,
        date: date,
        selectedTimes: selectedTimes.isNotEmpty ? selectedTimes : null,
        userNote: widget.additionalNote.isNotEmpty ? widget.additionalNote : null,
      );

      print('✅ [DiaryPreviewScreen] 일기 다시 생성 성공');

      if (mounted) {
        setState(() {
          _isRegenerating = false;
          _regenerateCount++;
          _currentDiary = result['preview'] as String? ?? '';
          _currentPointsToUse = result['pointsToUse'] as int? ?? 50;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('일기가 다시 생성되었습니다.'),
            backgroundColor: Palette.mainRed,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('❌ [DiaryPreviewScreen] 일기 다시 생성 실패: $e');
      if (mounted) {
        setState(() {
          _isRegenerating = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('일기 다시 생성 실패: ${e.toString().replaceAll('Exception: ', '')}'),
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Palette.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AI 육아 일기 생성',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Palette.mainRed,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('yyyy년 M월 d일 EEEE', 'ko_KR').format(DateTime.now()),
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 14,
                color: Palette.greyText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'STEP 04: 추가로 남기고 싶은 기록이 있나요?',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 16,
                color: Palette.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '아이의 하루가 하나의 이야기로 완성되었습니다.',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 14,
                color: Palette.greyText,
              ),
            ),
            const SizedBox(height: 24),
            // 일러스트 카드 (가로 스크롤)
            SizedBox(
              height: 150,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildIllustrationCard('🌅', '아침 기상'),
                  const SizedBox(width: 12),
                  _buildIllustrationCard('🍽️', '식사 시간'),
                  const SizedBox(width: 12),
                  _buildIllustrationCard('🧩', '블록 놀이'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // 오늘의 일기
            _buildSection(
              icon: Icons.lightbulb_outline,
              title: '오늘의 일기',
              child: _isRegenerating
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Palette.mainRed),
                        ),
                      ),
                    )
                  : Text(
                      _currentDiary.isEmpty
                          ? '일기 내용이 없습니다.'
                          : _currentDiary,
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 14,
                        color: Palette.black,
                        height: 1.6,
                      ),
                    ),
            ),
            const SizedBox(height: 24),
            // 포인트 정보
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Palette.mainRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.stars, color: Palette.mainRed, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '사용 포인트: $_currentPointsToUse',
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 14,
                      color: Palette.mainRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: (_regenerateCount < _maxRegenerate && !_isRegenerating)
                      ? _regenerateDiary
                      : null,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Palette.greyBorder),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '다시 생성하기',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _regenerateCount < _maxRegenerate
                              ? Palette.greyText
                              : Palette.greyBorder,
                        ),
                      ),
                      Text(
                        '(기회 ${_regenerateCount}/${_maxRegenerate}번)',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 10,
                          color: _regenerateCount < _maxRegenerate
                              ? Palette.greyText
                              : Palette.greyBorder,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveDiary,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.mainRed,
                    disabledBackgroundColor: Palette.greyBorder,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          '저장하기',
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
          ),
        ),
      ),
    );
  }

  Widget _buildIllustrationCard(String emoji, String label) {
    return Container(
      width: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 12,
              color: Palette.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: Palette.mainRed),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Palette.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}



