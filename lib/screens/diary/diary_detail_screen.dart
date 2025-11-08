import 'package:flutter/material.dart';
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
    final additionalNote = diaryData['additionalNote'] as String? ?? '';
    final selectedTags = (diaryData['selectedTags'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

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
          '일기',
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
                content.isEmpty ? '일기 내용이 없습니다.' : _removeDateFromDiary(content),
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
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  /// 일기 내용에서 날짜 제거
  String _removeDateFromDiary(String diary) {
    if (diary.isEmpty) return diary;
    
    String cleaned = diary.trim();
    
    // 날짜 패턴 제거 (예: "2023년 10월 1일", "2023.10.1", "10월 1일" 등)
    cleaned = cleaned.replaceAll(RegExp(r'^\d{4}년\s*\d{1,2}월\s*\d{1,2}일[,\s]*', multiLine: true), '');
    cleaned = cleaned.replaceAll(RegExp(r'^\d{4}\.\d{1,2}\.\d{1,2}[,\s]*', multiLine: true), '');
    cleaned = cleaned.replaceAll(RegExp(r'^\d{1,2}월\s*\d{1,2}일[,\s]*', multiLine: true), '');
    cleaned = cleaned.replaceAll(RegExp(r'^오늘은\s*\d{4}년[,\s]*', caseSensitive: false, multiLine: true), '');
    cleaned = cleaned.replaceAll(RegExp(r'^오늘은[,\s]*', caseSensitive: false, multiLine: true), '');
    
    // 요일 제거 (예: "월요일", "화요일", "수요일", "목요일", "금요일", "토요일", "일요일")
    cleaned = cleaned.replaceAll(RegExp(r'^(월|화|수|목|금|토|일)요일[,\s]*', multiLine: true), '');
    
    // 제목 패턴 제거 (예: "오늘의 일기", "일기" 등으로 시작하는 경우)
    cleaned = cleaned.replaceAll(RegExp(r'^(오늘의\s*일기|일기)[:：\s]*', caseSensitive: false, multiLine: true), '');
    
    return cleaned.trim();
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

