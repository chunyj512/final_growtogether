import 'package:flutter/material.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../utils/page_transitions.dart';
import 'diary_generating_screen.dart';

class DiaryAdditionalInputScreen extends StatefulWidget {
  final List<Map<String, dynamic>> selectedActivities;
  final DateTime? selectedDate;

  const DiaryAdditionalInputScreen({
    super.key,
    required this.selectedActivities,
    this.selectedDate,
  });

  @override
  State<DiaryAdditionalInputScreen> createState() => _DiaryAdditionalInputScreenState();
}

class _DiaryAdditionalInputScreenState extends State<DiaryAdditionalInputScreen> {
  final TextEditingController _textController = TextEditingController();
  final Set<String> _selectedTags = {};

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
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
            const SizedBox(height: 8),
            Text(
              widget.selectedActivities.isEmpty
                  ? '오늘의 기록을 남겨볼까요?'
                  : 'STEP 02 : 추가로 남기고 싶은 기록이 있나요?',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 16,
                color: Palette.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.selectedActivities.isEmpty
                  ? '오늘 아이에게 어떤 일이 있었나요? 자유롭게 적어주세요.'
                  : '오늘 아이에게 어떤 변화가 있었나요? 작은 시도나 웃음도 괜찮아요.',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 14,
                color: Palette.greyText,
              ),
            ),
            const SizedBox(height: 24),
            // 입력 카드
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
                    '오늘의 성장 한 줄 기록',
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Palette.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '오늘 아이에게 어떤 변화가 있었나요?',
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 14,
                      color: Palette.greyText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _textController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: '예: 오늘은 혼자서 숟가락을 잡으려 했어요.',
                      hintStyle: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 14,
                        color: Palette.greyText,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Palette.greyBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Palette.greyBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Palette.mainRed, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // 태그 버튼
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['#성취/시도', '#언어/표현', '#감정'].map((tag) {
                      final isSelected = _selectedTags.contains(tag);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedTags.remove(tag);
                            } else {
                              _selectedTags.add(tag);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Palette.mainRed.withOpacity(0.1)
                                : const Color(0xFFFFF0F0),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? Palette.mainRed : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontFamily: AppFonts.primaryFont,
                              fontSize: 12,
                              color: Palette.mainRed,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  // 힌트 메시지
                  Row(
                    children: [
                      Icon(Icons.lightbulb_outline, size: 16, color: Palette.greyText),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '짧은 문장이라도 괜찮아요. AI가 의미를 분석해드려요.',
                          style: TextStyle(
                            fontFamily: AppFonts.primaryFont,
                            fontSize: 12,
                            color: Palette.greyText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // 사진 첨부 섹션
                  Text(
                    '사진 첨부 (선택)',
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 14,
                      color: Palette.greyText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Palette.greyBorder),
                    ),
                    child: IconButton(
                      icon: Icon(Icons.add, color: Palette.mainRed, size: 32),
                      onPressed: () {
                        // 사진 선택 기능
                      },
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
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  FadePageRoute(
                    page: DiaryGeneratingScreen(
                      selectedActivities: widget.selectedActivities,
                      additionalNote: _textController.text,
                      selectedTags: _selectedTags.toList(),
                      selectedDate: widget.selectedDate,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Palette.mainRed,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                '일기 생성하기',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

