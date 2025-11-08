import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../utils/page_transitions.dart';
import '../../providers/todo_provider.dart';
import '../../providers/points_provider.dart';
import '../../providers/partner_provider.dart';
import '../todo/todo_page.dart';
import '../calendar/calendar_screen.dart';
import '../settings/settings_screen.dart';
import '../diary/diary_point_confirm_screen.dart';
import '../diary/diary_detail_screen.dart';
import '../counselor/counselor_selection_page.dart';
import '../../repos/diary_repo.dart';
import '../../repos/todo_ai_repo.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  int _currentIndex = 2;
  double _progress = 0.0; // 동적 진행률
  final DiaryRepo _diaryRepo = DiaryRepo();
  final TodoAiRepo _todoAiRepo = TodoAiRepo();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  bool _isLoadingRoutine = true;
  bool _isLoadingDiary = true;
  Map<String, dynamic>? _todayDiary; // 오늘의 일기
  Map<String, dynamic>? _partnerDiary; // 배우자 일기
  final PageController _diaryPageController = PageController();
  int _diaryPageIndex = 0; // 현재 일기 페이지 인덱스
  String _childName = '사랑둥이'; // 아이 이름
  int _daysTogether = 0; // 함께한 일수

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // PartnerProvider 초기화 후 데이터 로드
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
      await partnerProvider.loadPartnerInfo();
      _loadTodayRoutine();
      _loadTodayDiary();
      _loadChildInfo();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _diaryPageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // 앱이 포그라운드로 돌아올 때 새로고침
    if (state == AppLifecycleState.resumed) {
      _loadTodayRoutine();
      _loadTodayDiary();
    }
  }

  Future<void> _loadTodayRoutine() async {
    setState(() {
      _isLoadingRoutine = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() {
          _isLoadingRoutine = false;
        });
        return;
      }

      // 공유 childId 사용 (배우자 연동 시)
      final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
      final childId = partnerProvider.sharedChildId ?? user.uid;
      final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
      
      final todoProvider = Provider.of<TodoProvider>(context, listen: false);
      await todoProvider.loadRoutineRecommendation(
        childId: childId,
        date: date,
      );

      // 루틴이 없으면 v2로 생성
      final routineItems = todoProvider.routineItems;
      if (routineItems.isEmpty) {
        try {
          print('📝 [HomePage] 루틴이 없어서 v2로 생성 시작');
          final result = await _todoAiRepo.recommendRoutine(
            childId: childId,
            date: date,
          );
          print('✅ [HomePage] v2 루틴 생성 성공: ${result['recId']}');
          
          // 생성된 루틴 다시 로드
          await todoProvider.loadRoutineRecommendation(
            childId: childId,
            date: date,
          );
        } catch (e) {
          print('❌ [HomePage] v2 루틴 생성 실패: $e');
        }
      }

      // 루틴 진행률 계산 (UI는 Consumer에서 자동 업데이트)
      final finalRoutineItems = todoProvider.routineItems;
      if (finalRoutineItems.isNotEmpty) {
        final completedCount = finalRoutineItems.where((item) => item['done'] == true).length;
        final totalCount = finalRoutineItems.length;
        _progress = totalCount > 0 ? completedCount / totalCount : 0.0;
      } else {
        _progress = 0.0;
      }
    } catch (e) {
      print('❌ [HomePage] 루틴 로드 실패: $e');
      _progress = 0.0;
    } finally {
      setState(() {
        _isLoadingRoutine = false;
      });
    }
  }

  Future<void> _loadChildInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      // 공유 childId 사용 (배우자 연동 시)
      final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
      final childId = partnerProvider.sharedChildId ?? user.uid;
      
      final childDoc = await _db.collection('children').doc(childId).get();
      if (childDoc.exists) {
        final childData = childDoc.data();
        final birthDateTimestamp = childData?['birthDate'] as Timestamp?;
        final childName = childData?['name'] as String?;
        
        if (birthDateTimestamp != null) {
          final birthDate = birthDateTimestamp.toDate();
          final now = DateTime.now();
          final difference = now.difference(birthDate);
          final daysTogether = difference.inDays;
          
          setState(() {
            _daysTogether = daysTogether;
            if (childName != null && childName.isNotEmpty) {
              _childName = childName;
            }
          });
        }
      }
    } catch (e) {
      print('❌ [HomePage] 아이 정보 로드 실패: $e');
    }
  }

  Future<void> _loadTodayDiary() async {
    setState(() {
      _isLoadingDiary = true;
    });

    try {
      final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
      
      // 배우자가 있으면 두 일기 모두 조회, 없으면 자신의 일기만
      if (partnerProvider.isConnected) {
        final diaries = await _diaryRepo.getDiariesWithPartner(date, partnerUid: partnerProvider.partnerId);
        setState(() {
          _todayDiary = diaries['myDiary'];
          _partnerDiary = diaries['partnerDiary'];
          _isLoadingDiary = false;
          // 일기 페이지 인덱스 초기화 (자신의 일기가 있으면 0, 없으면 1)
          _diaryPageIndex = _todayDiary != null ? 0 : (_partnerDiary != null ? 1 : 0);
        });
      } else {
        final diary = await _diaryRepo.getDiary(date);
        setState(() {
          _todayDiary = diary;
          _partnerDiary = null;
          _isLoadingDiary = false;
          _diaryPageIndex = 0;
        });
      }
    } catch (e) {
      print('❌ [HomePage] 일기 로드 실패: $e');
      setState(() {
        _todayDiary = null;
        _isLoadingDiary = false;
      });
    }
  }

  String _getDiaryPreview(String content) {
    if (content.isEmpty) return '';
    
    // 첫 문장만 추출 (마침표, 느낌표, 물음표로 구분)
    final sentences = RegExp(r'[^.!?]+[.!?]+').allMatches(content);
    if (sentences.isNotEmpty) {
      return sentences.first.group(0)?.trim() ?? content.substring(0, content.length > 50 ? 50 : content.length);
    }
    
    // 문장 구분자가 없으면 50자까지만
    return content.length > 50 ? '${content.substring(0, 50)}...' : content;
  }


  void _onItemTapped(int index) {
    if (index == _currentIndex) return; // 같은 탭이면 무시
    
    if (index == 0) {
      // 캘린더 아이콘 클릭 시
      AppNavigator.replaceWith(context, const CalendarScreen());
    } else if (index == 1) {
      // 체크 아이콘 (To-do 페이지) 클릭 시
      AppNavigator.replaceWith(context, const TodoPage());
    } else if (index == 2) {
      // 홈은 현재 화면이므로 아무것도 안 함
      setState(() {
        _currentIndex = index;
      });
    } else if (index == 3) {
      // 검색 아이콘 (AI 상담창) 클릭 시
      AppNavigator.replaceWith(context, const CounselorSelectionPage());
    } else if (index == 4) {
      // 사람 아이콘 (설정 페이지) 클릭 시
      AppNavigator.replaceWith(context, const SettingsScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.background,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Palette.mainRed,
        unselectedItemColor: Palette.greyText,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.check_box), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
      ),
      body: Consumer<TodoProvider>(
        builder: (context, todoProvider, child) {
          // TodoProvider가 변경될 때마다 루틴 진행률 재계산
          final routineItems = todoProvider.routineItems;
          double currentProgress = _progress;
          if (routineItems.isNotEmpty) {
            final completedCount = routineItems.where((item) => item['done'] == true).length;
            final totalCount = routineItems.length;
            currentProgress = totalCount > 0 ? completedCount / totalCount : 0.0;
          }
          
          // 진행률이 변경되었으면 상태 업데이트
          if ((_progress - currentProgress).abs() > 0.01) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _progress = currentProgress;
                });
              }
            });
          }
          
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderSection(),
                  const SizedBox(height: 24),
                  _buildProgressRing(),
                  const SizedBox(height: 16),
                  _buildCurrentRoutineBanner(),
                  const SizedBox(height: 24),
                  _buildContentCards(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '아이와 함께하는 오늘',
          style: TextStyle(
            fontFamily: AppFonts.primaryFont,
            fontSize: 16,
            fontWeight: FontWeight.w300,
            color: Palette.black,
          ),
        ),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Palette.black,
            ),
            children: [
              TextSpan(text: '$_childName와 함께한지 '),
              TextSpan(
                text: '+$_daysTogether일',
                style: const TextStyle(
                  color: Palette.mainRed,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPointsCard() {
    return Consumer<PointsProvider>(
      builder: (context, pointsProvider, child) {
        final points = pointsProvider.points;
        final isLoading = pointsProvider.isLoading;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '보유 포인트',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Palette.black,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.stars,
                    color: Palette.mainRed,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isLoading ? '로딩 중...' : '${points}P',
                          style: TextStyle(
                            fontFamily: AppFonts.primaryFont,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Palette.mainRed,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '루틴 완료로 포인트를 모으세요',
                          style: TextStyle(
                            fontFamily: AppFonts.primaryFont,
                            fontSize: 12,
                            color: Palette.greyText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProgressRing() {
    return Center(
      child: Column(
        children: [
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 배경 링
                CustomPaint(
                  size: const Size(200, 200),
                  painter: _ProgressRingPainter(
                    progress: 1.0,
                    color: const Color(0xFFFFE8E8),
                    strokeWidth: 16,
                  ),
                ),
                // 진행률 링
                CustomPaint(
                  size: const Size(200, 200),
                  painter: _ProgressRingPainter(
                    progress: _progress,
                    color: const Color(0xFFFFB3B3),
                    strokeWidth: 16,
                  ),
                ),
                // 중앙 식물 이미지
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.transparent,
                  ),
                  child: Image.asset(
                    'assets/images/plant.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '루틴 진행률 ${(_progress * 100).toInt()}%',
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Palette.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentRoutineBanner() {
    return Consumer<TodoProvider>(
      builder: (context, todoProvider, child) {
        final routineItems = todoProvider.routineItems;
        
        if (_isLoadingRoutine || routineItems.isEmpty) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: Palette.mainRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Palette.mainRed.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.access_time,
                  color: Palette.mainRed,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '지금 하고 있는 루틴',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Palette.mainRed,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                    _isLoadingRoutine 
                        ? '루틴을 불러오는 중...'
                        : '오늘의 루틴을 생성해보세요',
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                          fontSize: 13,
                          color: Palette.greyText,
                        ),
                    ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // 현재 시간보다 이전 루틴 중 가장 가까운 루틴 찾기
        final now = DateTime.now();
        final currentHour = now.hour;
        final currentMinute = now.minute;
        
        Map<String, dynamic>? currentRoutine;
        int maxTimeDiff = -999999; // 음수 중 가장 큰 값 (즉, 가장 가까운 과거)
        
        // 현재 시간 이전의 루틴 중 가장 가까운 것 찾기
        for (var item in routineItems) {
          final timeStr = (item['time'] ?? '').toString();
          if (timeStr.isEmpty) continue;
          
          final timeMatch = RegExp(r'(\d{1,2})[:시](\d{1,2})?').firstMatch(timeStr);
          if (timeMatch != null) {
            final hour = int.tryParse(timeMatch.group(1) ?? '') ?? 0;
            final minute = int.tryParse(timeMatch.group(2) ?? '') ?? 0;
            
            final routineTime = hour * 60 + minute;
            final currentTime = currentHour * 60 + currentMinute;
            int timeDiff = routineTime - currentTime;
            
            // 현재 시간 이전(timeDiff < 0)이고 가장 가까운 루틴
            if (timeDiff < 0 && timeDiff > maxTimeDiff) {
              maxTimeDiff = timeDiff;
              currentRoutine = item;
            }
          }
        }
        
        // 현재 시간 이전 루틴이 없으면 가장 최근 루틴 찾기 (폴백)
        if (currentRoutine == null && routineItems.isNotEmpty) {
          // 모든 루틴 중 가장 늦은 시간의 루틴 선택
          for (var item in routineItems) {
            final timeStr = (item['time'] ?? '').toString();
            if (timeStr.isEmpty) continue;
            
            final timeMatch = RegExp(r'(\d{1,2})[:시](\d{1,2})?').firstMatch(timeStr);
            if (timeMatch != null) {
              final hour = int.tryParse(timeMatch.group(1) ?? '') ?? 0;
              final minute = int.tryParse(timeMatch.group(2) ?? '') ?? 0;
              
              final routineTime = hour * 60 + minute;
              
              if (currentRoutine == null) {
                currentRoutine = item;
                maxTimeDiff = routineTime;
              } else {
                final currentRoutineTimeStr = (currentRoutine['time'] ?? '').toString();
                final currentTimeMatch = RegExp(r'(\d{1,2})[:시](\d{1,2})?').firstMatch(currentRoutineTimeStr);
                if (currentTimeMatch != null) {
                  final currentRoutineHour = int.tryParse(currentTimeMatch.group(1) ?? '') ?? 0;
                  final currentRoutineMinute = int.tryParse(currentTimeMatch.group(2) ?? '') ?? 0;
                  final currentRoutineTime = currentRoutineHour * 60 + currentRoutineMinute;
                  
                  if (routineTime > currentRoutineTime) {
                    currentRoutine = item;
                    maxTimeDiff = routineTime;
                  }
                }
              }
            }
          }
        }

        final routineTime = currentRoutine?['time'] as String? ?? '';
        final routineTitle = currentRoutine != null
            ? (currentRoutine['title'] ?? currentRoutine['content'] ?? '').toString()
            : '';
        final isDone = currentRoutine?['done'] as bool? ?? false;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: isDone 
                ? Palette.mainRed.withOpacity(0.1)
                : Palette.mainRed.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDone 
                  ? Palette.mainRed.withOpacity(0.3)
                  : Palette.mainRed.withOpacity(0.5),
              width: isDone ? 1 : 2,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isDone ? Icons.check_circle : Icons.access_time,
                color: Palette.mainRed,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '지금 하고 있는 루틴',
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Palette.mainRed,
                          ),
                        ),
                        if (routineTime.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Palette.mainRed.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              routineTime,
                              style: TextStyle(
                                fontFamily: AppFonts.primaryFont,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Palette.mainRed,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      routineTitle.isNotEmpty 
                          ? routineTitle
                          : '오늘의 루틴을 확인해보세요',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 13,
                        color: routineTitle.isNotEmpty ? Palette.black : Palette.greyText,
                        fontWeight: routineTitle.isNotEmpty ? FontWeight.w500 : FontWeight.normal,
                  ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContentCards() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildPointsCard(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildDiaryCard(),
        ),
      ],
    );
  }

  Widget _buildDiaryCard() {
    // 일기 개수 확인
    final diaryCount = (_todayDiary != null ? 1 : 0) + (_partnerDiary != null ? 1 : 0);
    final hasMultipleDiaries = diaryCount > 1;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'AI 일기',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Palette.black,
                ),
              ),
              if (hasMultipleDiaries) ...[
                Row(
                  children: [
                    // 페이지 인디케이터
                    ...List.generate(diaryCount, (index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _diaryPageIndex == index
                              ? Palette.mainRed
                              : Palette.greyBorder,
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (_isLoadingDiary)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: CircularProgressIndicator(
                  color: Palette.mainRed,
                  strokeWidth: 2,
                ),
              ),
            )
          else if (diaryCount == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                '오늘의 일기를 작성해보세요',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 12,
                  color: Palette.greyText,
                ),
              ),
            )
          else if (hasMultipleDiaries)
            // 슬라이드 가능한 일기 카드
            SizedBox(
              height: 80, // 고정 높이
              child: PageView.builder(
                controller: _diaryPageController,
                onPageChanged: (index) {
                  setState(() {
                    _diaryPageIndex = index;
                  });
                },
                itemCount: diaryCount,
                itemBuilder: (context, index) {
                  // 자신의 일기가 있으면 0번, 배우자 일기는 1번
                  final diary = index == 0 && _todayDiary != null
                      ? _todayDiary
                      : _partnerDiary;
                  final isMyDiary = index == 0 && _todayDiary != null;
                  
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasMultipleDiaries) ...[
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: isMyDiary
                                    ? Palette.mainRed.withOpacity(0.1)
                                    : Palette.greyBorder.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isMyDiary ? '내 일기' : '배우자 일기',
                                style: TextStyle(
                                  fontFamily: AppFonts.primaryFont,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: isMyDiary ? Palette.mainRed : Palette.greyText,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      Expanded(
                        child: Text(
                          _getDiaryPreview(diary?['content'] ?? ''),
                          style: TextStyle(
                            fontFamily: AppFonts.primaryFont,
                            fontSize: 12,
                            color: Palette.black,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            )
          else
            // 일기가 하나만 있는 경우
            Text(
              _getDiaryPreview((_todayDiary ?? _partnerDiary)?['content'] ?? ''),
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 12,
                color: Palette.black,
                height: 1.5,
              ),
            ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () async {
              final diaryCount = (_todayDiary != null ? 1 : 0) + (_partnerDiary != null ? 1 : 0);
              
              if (diaryCount == 0) {
                // 일기가 없으면 만들러 가기
                await Navigator.push(
                  context,
                  FadePageRoute(page: const DiaryPointConfirmScreen()),
                );
                // 돌아왔을 때 일기 새로고침
                _loadTodayDiary();
              } else {
                // 현재 보고 있는 일기 가져오기
                final currentDiary = _diaryPageIndex == 0 && _todayDiary != null
                    ? _todayDiary
                    : _partnerDiary;
                
                if (currentDiary != null) {
                  // 일기가 있으면 상세 보기
                  AppTransitions.fade(
                    context,
                    DiaryDetailScreen(diaryData: currentDiary),
                  );
                }
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: Palette.mainRed,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _todayDiary == null ? '만들러 가기' : '보러 가기',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  _ProgressRingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // 시작 각도는 위쪽 (-90도)
    final startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}