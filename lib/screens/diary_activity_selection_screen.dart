import 'package:flutter/material.dart';
import '../theme/palette.dart';
import '../theme/fonts.dart';
import '../utils/page_transitions.dart';
import 'diary_additional_input_screen.dart';

class DiaryActivitySelectionScreen extends StatefulWidget {
  const DiaryActivitySelectionScreen({super.key});

  @override
  State<DiaryActivitySelectionScreen> createState() => _DiaryActivitySelectionScreenState();
}

class _DiaryActivitySelectionScreenState extends State<DiaryActivitySelectionScreen> {
  final Set<int> _selectedActivities = {};

  final List<Map<String, dynamic>> _activities = [
    {
      'time': '07:00',
      'title': '기상 & 기저귀 갈기',
      'description': '아이가 깼어요 😊 기저귀를 갈아주세요.',
      'hashtags': ['#기본 루틴'],
    },
    {
      'time': '07:30',
      'title': '아침 이유식',
      'description': '햇볕을 쬐면 비타민 D 합성에 좋아요.',
      'hashtags': ['#기본 루틴'],
    },
    {
      'time': '09:00',
      'title': '놀이 & 탐색',
      'description': '블록 쌓기로 소근육 발달을 도와요.',
      'hashtags': ['#발달 자극'],
    },
    {
      'time': '12:00',
      'title': '점심 식사',
      'description': '함께 식사하며 교감 시간을 가져요.',
      'hashtags': ['#기본 루틴'],
    },
    {
      'time': '13:00',
      'title': '낮잠',
      'description': '충분한 휴식이 성장에 중요해요.',
      'hashtags': ['#기본 루틴'],
    },
    {
      'time': '15:00',
      'title': '산책',
      'description': '자연을 관찰하며 감각을 자극해요.',
      'hashtags': ['#발달 자극'],
    },
    {
      'time': '18:00',
      'title': '저녁 식사',
      'description': '가족과 함께하는 따뜻한 시간이에요.',
      'hashtags': ['#기본 루틴'],
    },
    {
      'time': '19:30',
      'title': '책 읽기',
      'description': '언어 발달과 정서 안정에 도움이 돼요.',
      'hashtags': ['#발달 자극'],
    },
  ];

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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
                  'STEP 01 : 남기고 싶은 기억을 골라봐요!',
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 16,
                    color: Palette.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '아이와 오늘 한 활동을 선택해주세요.',
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 14,
                    color: Palette.greyText,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _activities.length,
              itemBuilder: (context, index) {
                final activity = _activities[index];
                final isSelected = _selectedActivities.contains(index);
                
                return _buildActivityCard(
                  activity: activity,
                  isSelected: isSelected,
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedActivities.remove(index);
                      } else {
                        _selectedActivities.add(index);
                      }
                    });
                  },
                );
              },
            ),
          ),
          // 다음 버튼
          Container(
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
                  onPressed: _selectedActivities.isNotEmpty
                      ? () {
                          Navigator.push(
                            context,
                            SlidePageRoute(
                              page: DiaryAdditionalInputScreen(
                                selectedActivities: _selectedActivities
                                    .map((i) => _activities[i])
                                    .toList(),
                              ),
                              direction: SlideDirection.left,
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.mainRed,
                    disabledBackgroundColor: Palette.greyBorder,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    '다음으로',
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
        ],
      ),
    );
  }

  Widget _buildActivityCard({
    required Map<String, dynamic> activity,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Palette.mainRed : Palette.greyBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        activity['time'] as String,
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Palette.black,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          activity['title'] as String,
                          style: TextStyle(
                            fontFamily: AppFonts.primaryFont,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Palette.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    activity['description'] as String,
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 14,
                      color: Palette.greyText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: (activity['hashtags'] as List<String>)
                        .map((tag) => Text(
                              tag,
                              style: TextStyle(
                                fontFamily: AppFonts.primaryFont,
                                fontSize: 12,
                                color: Palette.mainRed,
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Palette.mainRed : Palette.greyBorder,
                  width: 2,
                ),
                color: isSelected ? Palette.mainRed : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

