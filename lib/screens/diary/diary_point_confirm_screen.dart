import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../utils/page_transitions.dart';
import '../../providers/points_provider.dart';
import 'diary_activity_selection_screen.dart';

class DiaryPointConfirmScreen extends StatelessWidget {
  const DiaryPointConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final requiredPoints = 30;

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
      body: Consumer<PointsProvider>(
        builder: (context, pointsProvider, child) {
          final currentPoints = pointsProvider.points;
          final isLoading = pointsProvider.isLoading;
          final hasEnoughPoints = currentPoints >= requiredPoints;
          final remainingPoints = currentPoints - requiredPoints;

          return Padding(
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
                // 포인트 사용 안내 카드
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Palette.mainRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Palette.mainRed.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.stars,
                            color: Palette.mainRed,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '포인트 사용 안내',
                            style: TextStyle(
                              fontFamily: AppFonts.primaryFont,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Palette.mainRed,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildPointRow('필요 포인트', requiredPoints, Palette.mainRed),
                      const SizedBox(height: 12),
                      _buildPointRow(
                        '보유 포인트',
                        isLoading ? 0 : currentPoints,
                        isLoading ? Palette.greyText : Palette.black,
                      ),
                      const SizedBox(height: 12),
                      Divider(
                        color: Palette.greyText.withOpacity(0.3),
                        height: 1,
                      ),
                      const SizedBox(height: 12),
                      _buildPointRow(
                        '사용 후 잔여 포인트',
                        isLoading ? 0 : (hasEnoughPoints ? remainingPoints : currentPoints),
                        isLoading
                            ? Palette.greyText
                            : hasEnoughPoints
                                ? Palette.mainRed
                                : Colors.red,
                      ),
                      if (!hasEnoughPoints && !isLoading) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                color: Colors.red,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '포인트가 부족합니다. 루틴을 완료하여 포인트를 모으세요!',
                                  style: TextStyle(
                                    fontFamily: AppFonts.primaryFont,
                                    fontSize: 12,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // 진행 바
                if (!isLoading) ...[
                  Text(
                    '보유: ${currentPoints}P / 필요: ${requiredPoints}P',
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
                      value: hasEnoughPoints
                          ? 1.0
                          : currentPoints / requiredPoints,
                      minHeight: 8,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        hasEnoughPoints ? Palette.mainRed : Colors.orange,
                      ),
                    ),
                  ),
                ],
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
                        onPressed: hasEnoughPoints && !isLoading
                            ? () {
                                Navigator.push(
                                  context,
                                  SlidePageRoute(
                                    page: const DiaryActivitySelectionScreen(),
                                    direction: SlideDirection.left,
                                  ),
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: hasEnoughPoints && !isLoading
                              ? Palette.mainRed
                              : Colors.grey,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          isLoading
                              ? '로딩 중...'
                              : hasEnoughPoints
                                  ? '일기 생성'
                                  : '포인트 부족',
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
          );
        },
      ),
    );
  }

  Widget _buildPointRow(String label, int points, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: AppFonts.primaryFont,
            fontSize: 14,
            color: Palette.black,
          ),
        ),
        Text(
          '${points}P',
          style: TextStyle(
            fontFamily: AppFonts.primaryFont,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

