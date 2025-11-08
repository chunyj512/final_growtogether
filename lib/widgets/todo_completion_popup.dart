import 'package:flutter/material.dart';
import '../theme/palette.dart';
import '../theme/fonts.dart';

/// 할 일 완료를 표시하는 팝업
class TodoCompletionPopup extends StatelessWidget {
  final String title;
  final String? tip;
  final bool isPackageActivity;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;

  const TodoCompletionPopup({
    super.key,
    required this.title,
    this.tip,
    this.isPackageActivity = false,
    required this.onConfirm,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 제목
            Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: Palette.mainRed,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Palette.black,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // 안내 문구
            if (tip != null && tip!.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Palette.mainRed.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Palette.mainRed.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: Palette.mainRed,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '왜 이 일정이 추가되었나요?',
                            style: TextStyle(
                              fontFamily: AppFonts.primaryFont,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Palette.mainRed,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            tip!,
                            style: TextStyle(
                              fontFamily: AppFonts.primaryFont,
                              fontSize: 13,
                              color: Palette.black,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ] else if (isPackageActivity) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Palette.mainRed.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Palette.mainRed.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      color: Palette.mainRed,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '선택하신 팩에 따라 추가된 일정입니다.',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 13,
                          color: Palette.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            
            // 버튼
            Row(
              children: [
                if (onCancel != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        onCancel?.call();
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Palette.greyText.withOpacity(0.3)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        '취소',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Palette.greyText,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirm();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.mainRed,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      '완료하기',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 14,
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

  static void show(
    BuildContext context, {
    required String title,
    String? tip,
    bool isPackageActivity = false,
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => TodoCompletionPopup(
        title: title,
        tip: tip,
        isPackageActivity: isPackageActivity,
        onConfirm: onConfirm,
        onCancel: onCancel,
      ),
    );
  }
}



