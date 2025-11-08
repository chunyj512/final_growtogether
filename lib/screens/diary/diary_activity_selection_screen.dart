import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../repos/routine_repo.dart';
import '../../providers/partner_provider.dart';
import '../../utils/page_transitions.dart';
import 'diary_additional_input_screen.dart';

class DiaryActivitySelectionScreen extends StatefulWidget {
  final DateTime? selectedDate;
  
  const DiaryActivitySelectionScreen({
    super.key,
    this.selectedDate,
  });

  @override
  State<DiaryActivitySelectionScreen> createState() => _DiaryActivitySelectionScreenState();
}

class _DiaryActivitySelectionScreenState extends State<DiaryActivitySelectionScreen> {
  final Set<int> _selectedActivities = {};
  final RoutineRepo _routineRepo = RoutineRepo();
  
  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _activities = [];

  @override
  void initState() {
    super.initState();
    _loadTodayRoutine();
  }

  /// 선택된 날짜의 일정(routine_recommendations) 로드
  Future<void> _loadTodayRoutine() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('로그인이 필요합니다.');
      }

      final targetDate = widget.selectedDate ?? DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(targetDate);
      
      // 공유 childId 사용 (배우자 연동 시)
      final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
      final childId = partnerProvider.sharedChildId ?? user.uid;
      
      print('📖 [DiaryActivitySelectionScreen] 일정 로드 시작');
      print('   childId: $childId, date: $dateStr (선택된 날짜: ${widget.selectedDate != null ? "있음" : "없음(오늘)"})');

      // routine_recommendations에서 일정 가져오기
      final routineData = await _routineRepo.getRoutineRecommendation(
        childId: childId,
        date: dateStr,
      );

      final items = routineData?['items'] as List<dynamic>?;
      print('✅ [DiaryActivitySelectionScreen] 일정 로드 성공: ${items?.length ?? 0}개');

      // 일정 데이터를 활동 선택 화면 형식으로 변환 (일정이 없어도 빈 화면 표시)
      _activities = (items ?? []).map((item) {
        final time = (item['time'] ?? '').toString();
        final activity = (item['activity'] ?? '').toString();
        final tip = (item['tip'] ?? '').toString();
        
        // 활동 타입에 따라 태그 결정
        List<String> hashtags = [];
        final title = activity.toLowerCase();
        if (title.contains('식사') || title.contains('밥') || title.contains('이유식') || title.contains('모유') || title.contains('분유')) {
          hashtags = ['#기본 루틴'];
        } else if (title.contains('놀이') || title.contains('산책') || title.contains('탐색') || title.contains('활동')) {
          hashtags = ['#발달 자극'];
        } else if (title.contains('낮잠') || title.contains('취침') || title.contains('잠') || title.contains('수면')) {
          hashtags = ['#기본 루틴'];
        } else if (title.contains('책') || title.contains('읽기') || title.contains('독서')) {
          hashtags = ['#발달 자극'];
        } else if (title.contains('목욕') || title.contains('씻기')) {
          hashtags = ['#기본 루틴'];
        } else {
          hashtags = ['#기본 루틴'];
        }

        return {
          'time': time,
          'title': activity,
          'description': tip.isNotEmpty ? tip : activity,
          'hashtags': hashtags,
        };
      }).toList();

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ [DiaryActivitySelectionScreen] 일정 로드 실패: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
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
                  widget.selectedDate != null
                      ? '${DateFormat('M월 d일', 'ko_KR').format(widget.selectedDate!)} 아이와 한 활동을 선택해주세요.'
                      : '아이와 오늘 한 활동을 선택해주세요.',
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
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Palette.mainRed),
                    ),
                  )
                : _errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 48,
                                color: Colors.red[300],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _errorMessage!,
                                style: TextStyle(
                                  fontFamily: AppFonts.primaryFont,
                                  fontSize: 14,
                                  color: Palette.greyText,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: _loadTodayRoutine,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Palette.mainRed,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  '다시 시도',
                                  style: TextStyle(
                                    fontFamily: AppFonts.primaryFont,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _activities.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: 48,
                                    color: Palette.greyText,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    widget.selectedDate != null
                                        ? '${DateFormat('M월 d일', 'ko_KR').format(widget.selectedDate!)} 생성된 일정이 없습니다.'
                                        : '오늘 생성된 일정이 없습니다.',
                                    style: TextStyle(
                                      fontFamily: AppFonts.primaryFont,
                                      fontSize: 14,
                                      color: Palette.greyText,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '일정 없이도 일기를 작성할 수 있어요.',
                                    style: TextStyle(
                                      fontFamily: AppFonts.primaryFont,
                                      fontSize: 12,
                                      color: Palette.greyText,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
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
                  onPressed: _selectedActivities.isNotEmpty || _activities.isEmpty
                      ? () {
                          AppTransitions.fade(
                            context,
                            DiaryAdditionalInputScreen(
                              selectedActivities: _selectedActivities.isNotEmpty
                                  ? _selectedActivities
                                      .map((i) => _activities[i])
                                      .toList()
                                  : [], // 일정이 없으면 빈 리스트
                              selectedDate: widget.selectedDate,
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

