import 'package:flutter/material.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../utils/page_transitions.dart';
import 'diary_activity_selection_screen.dart';

class DiaryPointConfirmScreen extends StatelessWidget {
  const DiaryPointConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final requiredPoints = 30;
    final currentPoints = 220;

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
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AI 육아 일기 생성하기',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Palette.mainRed,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '포인트를 사용할까요?',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Palette.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '성장 의미 + 내일 조언이 포함돼요.',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 14,
                color: Palette.greyText,
              ),
            ),
            const SizedBox(height: 24),
            // 필요 포인트 카드
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '필요 포인트 ${requiredPoints}P',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Palette.mainRed,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 보유 포인트 및 진행 바
            Text(
              '보유: ${currentPoints}P',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 14,
                color: Palette.black,
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: currentPoints / (requiredPoints * 10),
                minHeight: 8,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(Palette.mainRed),
              ),
            ),
            const Spacer(),
            // 하단 버튼
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Palette.mainRed),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      '나중에 할래요',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Palette.mainRed,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      SlidePageRoute(
                        page: const DiaryActivitySelectionScreen(),
                        direction: SlideDirection.left,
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
                      '일기 생성',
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
          ],
        ),
      ),
    );
  }
}

