import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';

/// 로그인 후 아이 정보(activeTags, sleepPattern) 입력 화면
class ChildInfoSetupScreen extends StatefulWidget {
  const ChildInfoSetupScreen({super.key});

  @override
  State<ChildInfoSetupScreen> createState() => _ChildInfoSetupScreenState();
}

class _ChildInfoSetupScreenState extends State<ChildInfoSetupScreen> {
  final List<String> _selectedTags = [];
  String? _sleepPattern;
  bool _isLoading = false;

  // 사용 가능한 태그 목록
  final List<String> _availableTags = [
    'play',           // 놀이
    'outdoor',        // 야외 활동
    'language',       // 언어 발달
    'motor',          // 운동 발달
    'social',         // 사회성
    'cognitive',      // 인지 발달
    'creative',       // 창의성
    'music',          // 음악
    'reading',        // 독서
    'sensory',        // 감각 발달
  ];

  // 태그 한글 이름 매핑
  final Map<String, String> _tagNames = {
    'play': '놀이',
    'outdoor': '야외 활동',
    'language': '언어 발달',
    'motor': '운동 발달',
    'social': '사회성',
    'cognitive': '인지 발달',
    'creative': '창의성',
    'music': '음악',
    'reading': '독서',
    'sensory': '감각 발달',
  };

  // 수면 패턴 옵션
  final Map<String, String> _sleepPatternOptions = {
    'early': '일찍 자고 일찍 일어나요',
    'regular': '규칙적인 수면 패턴이에요',
    'late': '늦게 자고 늦게 일어나요',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              Text(
                '아이 정보를\n입력해주세요',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Palette.mainRed,
                  fontFamily: AppFonts.primaryFont,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                '더 나은 루틴 추천을 위해\n아이의 특성을 알려주세요',
                style: TextStyle(
                  fontSize: 14,
                  color: Palette.greyText,
                  fontFamily: AppFonts.primaryFont,
                ),
              ),

              const SizedBox(height: 40),

              // 관심 태그 선택
              Text(
                '아이가 좋아하는 활동 (복수 선택 가능)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Palette.black,
                  fontFamily: AppFonts.primaryFont,
                ),
              ),

              const SizedBox(height: 16),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableTags.map((tag) {
                  final isSelected = _selectedTags.contains(tag);
                  return FilterChip(
                    label: Text(
                      _tagNames[tag] ?? tag,
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: AppFonts.primaryFont,
                        color: isSelected ? Colors.white : Palette.black,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedTags.add(tag);
                        } else {
                          _selectedTags.remove(tag);
                        }
                      });
                    },
                    selectedColor: Palette.mainRed,
                    checkmarkColor: Colors.white,
                    backgroundColor: const Color(0xFFF9F9F9),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  );
                }).toList(),
              ),

              const SizedBox(height: 40),

              // 수면 패턴 선택
              Text(
                '아이의 수면 패턴',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Palette.black,
                  fontFamily: AppFonts.primaryFont,
                ),
              ),

              const SizedBox(height: 16),

              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F9F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButton<String>(
                  value: _sleepPattern,
                  isExpanded: true,
                  underline: const SizedBox(),
                  hint: Text(
                    '수면 패턴을 선택해주세요',
                    style: TextStyle(
                      color: Palette.greyText,
                      fontFamily: AppFonts.primaryFont,
                    ),
                  ),
                  items: _sleepPatternOptions.entries.map((entry) {
                    return DropdownMenuItem(
                      value: entry.key,
                      child: Text(
                        entry.value,
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          color: Palette.black,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _sleepPattern = value;
                    });
                  },
                ),
              ),

              const SizedBox(height: 50),

              // 저장 버튼
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: (_isLoading || _sleepPattern == null) ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.mainRed,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    disabledBackgroundColor: Colors.grey,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          '저장하기',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: AppFonts.primaryFont,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 20),

              // 건너뛰기 버튼
              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton(
                  onPressed: _isLoading ? null : _handleSkip,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Palette.greyText),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    '나중에 입력하기',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Palette.greyText,
                      fontFamily: AppFonts.primaryFont,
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

  Future<void> _handleSave() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showError('로그인이 필요합니다.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final docRef = FirebaseFirestore.instance
          .collection('children')
          .doc(user.uid);
      
      // 문서 존재 여부 확인
      final docSnapshot = await docRef.get();
      
      final updateData = {
        'activeTags': _selectedTags,
        'sleepPattern': _sleepPattern,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (docSnapshot.exists) {
        // 문서가 존재하면 업데이트
        await docRef.update(updateData);
      } else {
        // 문서가 없으면 생성 (기본값 포함)
        await docRef.set({
          ...updateData,
          'name': '', // 기본값
          'ageMonth': 0, // 기본값
          'selectedPackages': [], // 기본값
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;

      // 저장 성공 후 홈으로 이동
      Navigator.of(context).pushReplacementNamed('/home');
    } catch (e) {
      if (!mounted) return;
      _showError('저장 실패: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleSkip() async {
    // 건너뛰기 - 기본값으로 저장
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showError('로그인이 필요합니다.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final docRef = FirebaseFirestore.instance
          .collection('children')
          .doc(user.uid);
      
      // 문서 존재 여부 확인
      final docSnapshot = await docRef.get();
      
      final updateData = {
        'activeTags': [],
        'sleepPattern': 'regular',
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (docSnapshot.exists) {
        // 문서가 존재하면 업데이트
        await docRef.update(updateData);
      } else {
        // 문서가 없으면 생성 (기본값 포함)
        await docRef.set({
          ...updateData,
          'name': '', // 기본값
          'ageMonth': 0, // 기본값
          'selectedPackages': [], // 기본값
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;

      // 홈으로 이동
      Navigator.of(context).pushReplacementNamed('/home');
    } catch (e) {
      if (!mounted) return;
      _showError('저장 실패: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

