import 'package:flutter/material.dart';
import '../theme/palette.dart';
import '../theme/fonts.dart';

class CalendarDayItem extends StatelessWidget {
  final String date;
  final String week;
  final bool isSelected;

  const CalendarDayItem({
    super.key,
    required this.date,
    required this.week,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    // 선택 상태에 따른 색상 명시적 설정
    final weekColor = isSelected ? Colors.white : Palette.greyText;
    final dateColor = isSelected ? Colors.white : Palette.black;
    
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: isSelected ? Palette.mainRed : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            week,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: weekColor,
              fontFamily: AppFonts.primaryFont,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: dateColor,
              fontFamily: AppFonts.primaryFont,
            ),
          ),
        ],
      ),
    );
  }
}