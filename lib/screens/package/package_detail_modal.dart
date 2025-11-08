import 'package:flutter/material.dart';
import '../../data/package_data.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';

class PackageDetailModal extends StatelessWidget {
  final String packageName;
  final VoidCallback onApply;

  const PackageDetailModal({
    super.key,
    required this.packageName,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final packageData = PackageData.getPackageDetails()[packageName];
    if (packageData == null) {
      return const SizedBox.shrink();
    }

    final category = packageData['category'] as String? ?? '';
    final description = packageData['description'] as String? ?? '';
    final scheduleExamples = packageData['scheduleExamples'] as List<dynamic>? ?? [];
    final recommendedAge = packageData['recommendedAge'] as String? ?? '';
    final ageDescription = packageData['ageDescription'] as String? ?? '';
    final expectedChanges = packageData['expectedChanges'] as String? ?? '';
    final icon = packageData['icon'] as String? ?? '';

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // 헤더
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE8E8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    category,
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 12,
                      color: Palette.mainRed,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: Palette.black),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          // 제목
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Text(
                  packageName,
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Palette.mainRed,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  icon,
                  style: const TextStyle(fontSize: 24),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // 내용
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection(
                    '패키지 소개',
                    Text(
                      description,
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 14,
                        color: Palette.black,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    '일정 예시',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: scheduleExamples.map((example) {
                        final icon = example['icon'] as String? ?? '';
                        final text = example['text'] as String? ?? '';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                icon,
                                style: const TextStyle(fontSize: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  text,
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
                  const SizedBox(height: 24),
                  _buildSection(
                    '추천 나이',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recommendedAge,
                          style: TextStyle(
                            fontFamily: AppFonts.primaryFont,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Palette.mainRed,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          ageDescription,
                          style: TextStyle(
                            fontFamily: AppFonts.primaryFont,
                            fontSize: 14,
                            color: Palette.black,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildSection(
                    '예상 변화',
                    Text(
                      expectedChanges,
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 14,
                        color: Palette.black,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          // 적용하기 버튼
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
                  onPressed: () {
                    onApply();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.mainRed,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    '적용하기',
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

  Widget _buildSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: AppFonts.primaryFont,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Palette.black,
          ),
        ),
        const SizedBox(height: 12),
        content,
      ],
    );
  }
}

