import 'package:flutter/material.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';

/// 계획 상세 설명 페이지
class TaskDetailPage extends StatefulWidget {
  final String taskTitle;
  final Map<String, dynamic> details;
  final bool isExistingTask; // 이미 존재하는 일정인지 여부

  const TaskDetailPage({
    super.key,
    required this.taskTitle,
    required this.details,
    this.isExistingTask = false, // 기본값은 false (새 일정 추가)
  });

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {

  @override
  Widget build(BuildContext context) {
    final category = widget.details['category'] as String? ?? '일상';
    final purpose = widget.details['purpose'] as String? ?? '';
    final materials = widget.details['materials'] as String? ?? '';
    final method = widget.details['method'] as String? ?? '';
    final conversationExamples = widget.details['conversationExamples'] as String? ?? '';
    final developmentPoints = widget.details['developmentPoints'] as String? ?? '';
    final recordPoints = widget.details['recordPoints'] as String? ?? '';

    return Scaffold(
      backgroundColor: Palette.background,
      body: SafeArea(
        child: Column(
          children: [
            // 헤더
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(category),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 12,
                        color: _getCategoryTextColor(category),
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Palette.mainRed, size: 24),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            // 제목
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    widget.taskTitle,
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Palette.mainRed,
                    ),
                  ),
                ),
            ),
            const Divider(color: Color(0xFFE0E0E0), height: 24, thickness: 1),
            // 내용
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (purpose.isNotEmpty) ...[
                      _buildSection('오늘의 목적', purpose),
                      const SizedBox(height: 20),
                    ],
                    if (materials.isNotEmpty) ...[
                      _buildSection('준비물', materials),
                      const SizedBox(height: 20),
                    ],
                    if (method.isNotEmpty) ...[
                      _buildSection('진행방법', method, isNumbered: true),
                      const SizedBox(height: 20),
                    ],
                    if (conversationExamples.isNotEmpty) ...[
                      _buildSection('대화 예시', conversationExamples),
                      const SizedBox(height: 20),
                    ],
                    if (developmentPoints.isNotEmpty) ...[
                      _buildSection('발달 포인트', developmentPoints, isBullet: true),
                      const SizedBox(height: 20),
                    ],
                    if (recordPoints.isNotEmpty) ...[
                      _buildSection('기록 포인트', recordPoints, isBullet: true),
                      const SizedBox(height: 20),
                    ],
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content, {bool isNumbered = false, bool isBullet = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: AppFonts.primaryFont,
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Palette.black,
          ),
        ),
        const SizedBox(height: 10),
        if (isNumbered || isBullet)
          _buildListContent(content, isNumbered: isNumbered, isBullet: isBullet)
        else
          Text(
            content,
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 14,
              color: Palette.black,
              height: 1.6,
            ),
          ),
      ],
    );
  }

  Widget _buildListContent(String content, {bool isNumbered = false, bool isBullet = false}) {
    final lines = content.split('\n').where((line) => line.trim().isNotEmpty).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        final trimmedLine = line.trim();
        // 번호가 이미 포함되어 있는지 확인
        final hasNumber = isNumbered && RegExp(r'^\d+\.').hasMatch(trimmedLine);
        final hasBullet = isBullet && (trimmedLine.startsWith('·') || trimmedLine.startsWith('-'));
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isNumbered && !hasNumber)
                Text(
                  '${lines.indexOf(line) + 1}. ',
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 14,
                    color: Palette.black,
                  ),
                )
              else if (isBullet && !hasBullet)
                Text(
                  '· ',
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 14,
                    color: Palette.black,
                  ),
                ),
              Expanded(
                child: Text(
                  trimmedLine,
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 14,
                    color: Palette.black,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Color _getCategoryColor(String category) {
    if (category.contains('몬테소리')) {
      return const Color(0xFFFFF4E6);
    } else if (category.contains('편식')) {
      return const Color(0xFFFFE8E8);
    } else if (category.contains('워킹맘') || category.contains('대디')) {
      return const Color(0xFFFFF4E6);
    }
    return const Color(0xFFE8F4FF);
  }

  Color _getCategoryTextColor(String category) {
    if (category.contains('몬테소리')) {
      return const Color(0xFF8B6914);
    } else if (category.contains('편식')) {
      return Palette.mainRed;
    } else if (category.contains('워킹맘') || category.contains('대디')) {
      return const Color(0xFF8B6914);
    }
    return const Color(0xFF1E88E5);
  }
}
