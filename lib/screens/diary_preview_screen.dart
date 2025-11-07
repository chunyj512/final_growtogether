import 'package:flutter/material.dart';
import '../theme/palette.dart';
import '../theme/fonts.dart';

class DiaryPreviewScreen extends StatefulWidget {
  final List<Map<String, dynamic>> selectedActivities;
  final String additionalNote;
  final List<String> selectedTags;

  const DiaryPreviewScreen({
    super.key,
    required this.selectedActivities,
    required this.additionalNote,
    required this.selectedTags,
  });

  @override
  State<DiaryPreviewScreen> createState() => _DiaryPreviewScreenState();
}

class _DiaryPreviewScreenState extends State<DiaryPreviewScreen> {
  int _regenerateCount = 0;
  final int _maxRegenerate = 3;

  // 생성된 일기 내용 (실제로는 AI로 생성되지만 여기서는 샘플 데이터)
  final String _generatedDiary = '''오늘 아침 7시, 아이는 밝은 웃음과 함께 눈을 떴습니다.
기저귀를 갈아줄 때 발을 차며 장난을 쳤고, 아침 식사 시간에는 스스로 숟가락을 잡으려는 시도를 여러 번 했습니다. 아직은 흘리는 양이 많았지만, 스스로 해보려는 모습이 무척 대견했어요.
9시쯤에는 블록 놀이를 하며 집중력을 보였고, 블록을 두 개 이상 쌓아 올리며 성취감을 느낀 듯 환하게 웃었습니다.
낮잠을 1시간 정도 잔 뒤에는 산책을 나가 맑은 바람을 맞으며 다양한 소리를 듣고, 새와 나무를 가리키며 관심을 표현했어요.
저녁에는 부모님과 그림책을 읽으며 하루를 마무리했습니다.''';

  final List<String> _emotions = ['성취감', '호기심', '만족스러움', '차분함'];

  final List<String> _growthPoints = [
    '자립심 발달: 숟가락을 스스로 잡으려는 시도가 늘었어요.',
    '집중력 향상: 블록 놀이에서 전보다 긴 시간 집중했어요.',
    '관심 표현: 산책 중 사물을 가리키며 표현하려 했어요.',
    '정서 안정: 부모와 함께하는 책 읽기에 차분하게 집중했어요.',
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
              child: Text(
                _generatedDiary,
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 14,
                  color: Palette.black,
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 24),
            // 오늘의 감정
            _buildSection(
              icon: Icons.cloud_outlined,
              title: '오늘의 감정',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _emotions.map((emotion) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Palette.mainRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      emotion,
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
            const SizedBox(height: 24),
            // 성장 포인트
            _buildSection(
              icon: Icons.eco_outlined,
              title: '성장 포인트',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _growthPoints.map((point) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(top: 6, right: 8),
                          decoration: BoxDecoration(
                            color: Palette.mainRed,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            point,
                            style: TextStyle(
                              fontFamily: AppFonts.primaryFont,
                              fontSize: 14,
                              color: Palette.black,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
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
                  onPressed: _regenerateCount < _maxRegenerate
                      ? () {
                          setState(() {
                            _regenerateCount++;
                          });
                          // 다시 생성 로직
                        }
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
                          color: Palette.greyText,
                        ),
                      ),
                      Text(
                        '(기회 ${_regenerateCount}/${_maxRegenerate}번)',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 10,
                          color: Palette.greyText,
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
                  onPressed: () {
                    // 일기 저장 로직
                    Navigator.popUntil(context, (route) => route.isFirst);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('일기가 저장되었습니다.'),
                        duration: Duration(seconds: 2),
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



