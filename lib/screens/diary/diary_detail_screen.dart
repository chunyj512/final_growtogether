import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';

/// 저장된 일기 상세 보기 화면
class DiaryDetailScreen extends StatelessWidget {
  final Map<String, dynamic> diaryData;

  const DiaryDetailScreen({
    super.key,
    required this.diaryData,
  });

  @override
  Widget build(BuildContext context) {
    final content = diaryData['content'] as String? ?? '';
    final date = diaryData['date'] as String? ?? '';
    final additionalNote = diaryData['additionalNote'] as String? ?? '';
    final selectedTags = (diaryData['selectedTags'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    final pointsUsed = diaryData['pointsUsed'] as int? ?? 50;

    return Scaffold(
      backgroundColor: Palette.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Palette.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          date.isNotEmpty
              ? DateFormat('yyyy년 MM월 dd일', 'ko_KR')
                  .format(DateFormat('yyyy-MM-dd').parse(date))
              : '일기',
          style: TextStyle(
            fontFamily: AppFonts.primaryFont,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Palette.black,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 오늘의 일기
            _buildSection(
              icon: Icons.lightbulb_outline,
              title: '오늘의 일기',
              child: Text(
                content.isEmpty ? '일기 내용이 없습니다.' : content,
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 14,
                  color: Palette.black,
                  height: 1.6,
                ),
              ),
            ),
            if (additionalNote.isNotEmpty) ...[
              const SizedBox(height: 24),
              // 추가 메모
              _buildSection(
                icon: Icons.note_outlined,
                title: '추가 메모',
                child: Text(
                  additionalNote,
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 14,
                    color: Palette.black,
                    height: 1.6,
                  ),
                ),
              ),
            ],
            if (selectedTags.isNotEmpty) ...[
              const SizedBox(height: 24),
              // 태그
              _buildSection(
                icon: Icons.label_outline,
                title: '태그',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: selectedTags.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Palette.mainRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 12,
                          color: Palette.mainRed,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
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
                    '사용 포인트: $pointsUsed',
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

