import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../utils/page_transitions.dart';
import 'todo_ai_page.dart';
import '../home/home_page.dart';
import '../calendar/calendar_screen.dart';
import '../settings/settings_screen.dart';
import '../counselor/counselor_selection_page.dart';
import '../../widgets/calendar_day_item.dart';
import '../../widgets/todo_completion_popup.dart';
import '../../widgets/points_earned_animation.dart';
import 'activity_detail_modal.dart';
import '../../providers/todo_provider.dart';
import '../../providers/partner_provider.dart';
import '../../repos/todo_ai_repo.dart';
import '../../repos/routine_repo.dart';
import 'task_detail_page.dart';
import '../diary/diary_activity_selection_screen.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  String _selectedParent = 'all'; // 'all', 'mom', 'dad'
  String? _filterStatus; // null: 전체, 'completed': 완료, 'pending': 미완료
  bool _isLoading = false;
  bool _isLoadingRoutine = false;
  final TodoAiRepo _todoAiRepo = TodoAiRepo();
  final RoutineRepo _routineRepo = RoutineRepo();
  DateTime _selectedDate = DateTime.now(); // 선택된 날짜
  String? _currentChildId; // 현재 사용자의 childId
  String? _currentRecId; // 현재 날짜의 루틴 추천 ID
  
  @override
  void initState() {
    super.initState();
    // PartnerProvider 초기화 후 사용자 정보 초기화
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeUser();
    });
  }

  /// 사용자 정보 초기화 및 루틴 로드
  Future<void> _initializeUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('로그인이 필요합니다.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    
    // 공유 childId 사용 (배우자 연동 시)
    final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
    final isConnected = partnerProvider.isConnected;
    
    // 배우자 연동 해제 시 필터 초기화 (연동 해제는 불가능하지만 안전장치)
    if (!isConnected && _selectedParent != 'all') {
      setState(() {
        _selectedParent = 'all';
      });
    }
    
    setState(() {
      _currentChildId = partnerProvider.sharedChildId ?? user.uid;
    });
    
    await _loadRoutineForDate(_selectedDate);
  }

  /// 필터 아이콘 위젯 빌더 (중복 코드 제거)
  Widget _buildFilterIcon({
    required IconData icon,
    required bool isSelected,
    required bool isEnabled,
    required VoidCallback onTap,
    bool isLight = false,
  }) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? Palette.mainRed.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Palette.mainRed : Colors.transparent,
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isEnabled
              ? (isSelected 
                  ? Palette.mainRed 
                  : (isLight ? Palette.greyText.withOpacity(0.6) : Palette.greyText))
              : Palette.greyText.withOpacity(0.3),
        ),
      ),
    );
  }

  /// 부모 필터에 따라 아이템 필터링 (완료한 사람 기준)
  List<Map<String, dynamic>> _filterItemsByParent(List<Map<String, dynamic>> items) {
    // 'all'이면 전체 반환
    if (_selectedParent == 'all') {
      return items;
    }
    
    final user = FirebaseAuth.instance.currentUser;
    final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
    final myUid = user?.uid;
    final partnerUid = partnerProvider.partnerId;
    final isConnected = partnerProvider.isConnected;
    
    // 연동되지 않았거나 사용자 정보가 없으면 전체 반환
    if (!isConnected || myUid == null) {
      print('🔍 [TodoPage] 필터링 스킵: 연동 안됨 또는 사용자 정보 없음');
      return items;
    }
    
    // 필터에 따라 완료한 사람의 UID 결정
    String? targetUid;
    if (_selectedParent == 'mom') {
      targetUid = myUid;
    } else if (_selectedParent == 'dad') {
      targetUid = partnerUid;
    }
    
    // targetUid가 없으면 전체 반환
    if (targetUid == null) {
      print('🔍 [TodoPage] 필터링 스킵: targetUid 없음');
      return items;
    }
    
    print('🔍 [TodoPage] 필터링 시작: _selectedParent=$_selectedParent, targetUid=$targetUid, 전체 아이템=${items.length}개');
    
    // completedBy로 필터링 (완료한 사람 기준)
    final filtered = items.where((item) {
      final completedBy = item['completedBy'] as String?;
      final done = item['done'] as bool? ?? false;
      
      // 완료된 아이템만 필터링 대상
      if (!done) {
        return false; // 미완료 아이템은 제외
      }
      
      // 완료한 사람이 targetUid와 일치하는지 확인
      final matches = completedBy != null && completedBy == targetUid;
      if (!matches && completedBy != null) {
        print('   - 제외: completedBy=$completedBy, targetUid=$targetUid');
      }
      return matches;
    }).toList();
    
    print('🔍 [TodoPage] 필터링 완료: ${filtered.length}개 아이템');
    return filtered;
  }

  /// 선택된 날짜의 루틴 로드
  Future<void> _loadRoutineForDate(DateTime date) async {
    if (_currentChildId == null) return;
    
    setState(() {
      _isLoadingRoutine = true;
    });
    
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      setState(() {
        _currentRecId = '${dateStr}_$_currentChildId';
      });
      
      final todoProvider = Provider.of<TodoProvider>(context, listen: false);
      await todoProvider.loadRoutineRecommendation(
        childId: _currentChildId!,
        date: dateStr,
      );
    } catch (e) {
      print('❌ [TodoPage] 루틴 로드 실패: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('일정을 불러오는데 실패했습니다: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingRoutine = false;
        });
      }
    }
  }

  /// 특정 날짜로 이동
  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
    _loadRoutineForDate(date);
  }

  /// 현재 날짜 정보 가져오기
  int _getDay() {
    return _selectedDate.day;
  }

  String _getDayOfWeek() {
    final weekdays = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];
    return weekdays[_selectedDate.weekday - 1];
  }

  String _getMonthYear() {
    return DateFormat('M월 yyyy', 'ko_KR').format(_selectedDate);
  }

  /// AI 루틴 추천 받기 (하루 일정 생성)
  Future<void> _requestRoutineRecommendation() async {
    if (_currentChildId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('로그인이 필요합니다.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    setState(() => _isLoading = true);
    
    // 전체 화면 로딩 다이얼로그 표시
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false, // 뒤로가기 방지
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Palette.mainRed),
                ),
                const SizedBox(height: 24),
                Text(
                  '하루 일정 생성 중...',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Palette.black,
                    fontFamily: AppFonts.primaryFont,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '잠시만 기다려주세요',
                  style: TextStyle(
                    fontSize: 14,
                    color: Palette.greyText,
                    fontFamily: AppFonts.primaryFont,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    
    try {
      final date = DateFormat('yyyy-MM-dd').format(_selectedDate);
      
      // AI 루틴 추천 호출
      final result = await _todoAiRepo.recommendRoutine(
        childId: _currentChildId!,
        date: date,
      );
      
      print('✅ 루틴 추천 받기 성공: ${result['recId']}');
      
      setState(() {
        _currentRecId = result['recId'] as String?;
      });
      
      // 데이터 로드하여 UI 업데이트
      final todoProvider = Provider.of<TodoProvider>(context, listen: false);
      await todoProvider.loadRoutineRecommendation(
        childId: _currentChildId!,
        date: date,
      );
      
      // 로딩 다이얼로그 닫기
      if (mounted) {
        Navigator.of(context).pop();
      }
      
      // 성공 메시지
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('하루 일정이 생성되었습니다!'),
            backgroundColor: Palette.mainRed,
          ),
        );
      }
    } catch (e) {
      print('❌ [TodoPage] 루틴 추천 실패: $e');
      
      // 로딩 다이얼로그 닫기
      if (mounted) {
        Navigator.of(context).pop();
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('루틴 추천 실패: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600; // 모바일 기준
    final isVerySmallScreen = screenWidth < 400; // 매우 작은 화면
    
    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: false,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(isSmallScreen ? 90 : 100),
        child: Container(
          color: Palette.background,
          child: SafeArea(
            bottom: false,
            child: AppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Palette.background,
              elevation: 0,
              scrolledUnderElevation: 0,
              surfaceTintColor: Colors.transparent,
              toolbarHeight: isSmallScreen ? 90 : 100,
              flexibleSpace: null,
              title: Padding(
                padding: EdgeInsets.only(top: 16.0, left: isSmallScreen ? 8.0 : 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_getDay()}',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 32 : 40,
                        fontWeight: FontWeight.bold,
                        color: Palette.black,
                        fontFamily: AppFonts.primaryFont,
                      ),
                    ),
                    SizedBox(width: isSmallScreen ? 8 : 12),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getDayOfWeek(),
                            style: TextStyle(
                              fontSize: 18,
                              color: Palette.greyText,
                              fontFamily: AppFonts.primaryFont,
                            ),
                            softWrap: true,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _getMonthYear(),
                            style: TextStyle(
                              fontSize: 18,
                              color: Palette.greyText,
                              fontFamily: AppFonts.primaryFont,
                            ),
                            softWrap: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                Padding(
                  padding: EdgeInsets.only(
                    top: 24.0,
                    right: isSmallScreen ? 4.0 : 16.0,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 일기 만들기 버튼
                      isVerySmallScreen
                          ? IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  FadePageRoute(
                                    page: DiaryActivitySelectionScreen(
                                      selectedDate: _selectedDate,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.book, color: Colors.white),
                              style: IconButton.styleFrom(
                                backgroundColor: Palette.mainRed,
                                padding: const EdgeInsets.all(12),
                              ),
                              tooltip: '일기 만들기',
                            )
                          : ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  FadePageRoute(
                                    page: DiaryActivitySelectionScreen(
                                      selectedDate: _selectedDate,
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Palette.mainRed,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: isSmallScreen ? 6 : 10,
                                  vertical: 8,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.book, size: 16, color: Colors.white),
                                  if (!isSmallScreen) ...[
                                    const SizedBox(width: 4),
                                    Text(
                                      '일기 만들기',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: isSmallScreen ? 10 : 12,
                                        fontWeight: FontWeight.w500,
                                        fontFamily: AppFonts.primaryFont,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                      SizedBox(width: isSmallScreen ? 6 : 8),
                      // 다시 생성 버튼
                      isVerySmallScreen
                          ? IconButton(
                              onPressed: _isLoading ? null : _requestRoutineRecommendation,
                              icon: Icon(
                                _isLoading ? Icons.refresh : Icons.auto_awesome,
                                color: Palette.mainRed,
                              ),
                              style: IconButton.styleFrom(
                                backgroundColor: Palette.buttonBg,
                                padding: const EdgeInsets.all(12),
                              ),
                              tooltip: _isLoading ? '생성 중...' : '다시 생성',
                            )
                          : ElevatedButton(
                              onPressed: _isLoading ? null : _requestRoutineRecommendation,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Palette.buttonBg,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: isSmallScreen ? 8 : 12,
                                  vertical: 8,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _isLoading ? Icons.refresh : Icons.auto_awesome,
                                    size: 16,
                                    color: Palette.mainRed,
                                  ),
                                  if (!isSmallScreen) ...[
                                    const SizedBox(width: 4),
                                    Text(
                                      _isLoading ? '생성 중...' : '다시 생성',
                                      style: TextStyle(
                                        color: Palette.mainRed,
                                        fontSize: isSmallScreen ? 12 : 13,
                                        fontWeight: FontWeight.w500,
                                        fontFamily: AppFonts.primaryFont,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // 고정 헤더 영역 (배경색: Palette.background)
          Container(
            color: Palette.background,
            child: Column(
              children: [
                _buildCalendarBar(),
                SizedBox(height: isSmallScreen ? 8 : 12),
                _buildParentSelector(),
                // 구분선 추가
                Container(
                  height: 1,
                  color: Palette.greyBorder.withOpacity(0.5),
                ),
              ],
            ),
          ),
          // 스크롤 가능한 콘텐츠 영역 (흰색 배경)
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
              ),
              child: ClipRect(
                child: _buildScheduleList(),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Palette.mainRed,
        unselectedItemColor: Palette.greyText,
        onTap: (index) {
          if (index == 1) return; // 현재 화면
          
          if (index == 0) {
            AppNavigator.replaceWith(context, const CalendarScreen());
          } else if (index == 2) {
            AppNavigator.replaceWith(context, const HomePage());
          } else if (index == 3) {
            AppNavigator.replaceWith(context, const CounselorSelectionPage());
          } else if (index == 4) {
            AppNavigator.replaceWith(context, const SettingsScreen());
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.check_box), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.width < 600 ? 70 : 0,
          right: MediaQuery.of(context).size.width < 600 ? 12 : 0,
        ),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              FadePageRoute(page: const TodoAiPage()),
            );
          },
          backgroundColor: Palette.mainRed,
          child: const Icon(Icons.add, color: Colors.white),
          mini: true,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildCalendarBar() {
    final weekday = _selectedDate.weekday; // 1=월요일, 7=일요일
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 16 : 24,
        vertical: isSmallScreen ? 8 : 12,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(7, (index) {
          final targetDate = _selectedDate.add(Duration(days: index - (weekday - 1)));
          final date = targetDate.day.toString();
          final weekdays = ['월', '화', '수', '목', '금', '토', '일'];
          final week = weekdays[index];
          final isSelected = targetDate.year == _selectedDate.year &&
              targetDate.month == _selectedDate.month &&
              targetDate.day == _selectedDate.day;

          return Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 2 : 4),
              child: GestureDetector(
                onTap: () => _selectDate(targetDate),
                child: CalendarDayItem(
                  date: date,
                  week: week,
                  isSelected: isSelected,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }



  Widget _buildParentSelector() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 16 : 24,
        vertical: isSmallScreen ? 8 : 10,
      ),
      child: Row(
        children: [
          Text(
            '시간',
            style: TextStyle(
              fontSize: isSmallScreen ? 11 : 12,
              color: Palette.greyText,
              fontFamily: AppFonts.primaryFont,
            ),
          ),
          SizedBox(width: isSmallScreen ? 12 : 16),
          Expanded(
            child: Text(
              '할 일',
              style: TextStyle(
                fontSize: isSmallScreen ? 11 : 12,
                color: Palette.greyText,
                fontFamily: AppFonts.primaryFont,
              ),
            ),
          ),
          SizedBox(width: isSmallScreen ? 6 : 8),
          // 필터 아이콘들
          Consumer<PartnerProvider>(
            builder: (context, partnerProvider, child) {
              final isConnected = partnerProvider.isConnected;
              
              return Row(
                children: [
                  // 내가 한 것 아이콘 (진한 색)
                  _buildFilterIcon(
                    icon: Icons.person,
                    isSelected: _selectedParent == 'mom',
                    isEnabled: isConnected,
                    onTap: () {
                      print('🔍 [TodoPage] 필터 변경: mom 클릭, 현재=$_selectedParent');
                      setState(() {
                        _selectedParent = _selectedParent == 'mom' ? 'all' : 'mom';
                        print('🔍 [TodoPage] 필터 변경 후: $_selectedParent');
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  // 배우자가 한 것 아이콘 (연한 색)
                  _buildFilterIcon(
                    icon: Icons.person_outline,
                    isSelected: _selectedParent == 'dad',
                    isEnabled: isConnected,
                    isLight: true,
                    onTap: () {
                      print('🔍 [TodoPage] 필터 변경: dad 클릭, 현재=$_selectedParent');
                      setState(() {
                        _selectedParent = _selectedParent == 'dad' ? 'all' : 'dad';
                        print('🔍 [TodoPage] 필터 변경 후: $_selectedParent');
                      });
                    },
                  ),
                ],
              );
            },
          ),
          const SizedBox(width: 8),
          // 필터 아이콘
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list, size: 20, color: Palette.greyText),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onSelected: (value) {
              setState(() {
                if (value == 'all') {
                  _filterStatus = null;
                } else {
                  _filterStatus = value;
                }
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'all',
                child: Row(
                  children: [
                    Icon(
                      _filterStatus == null ? Icons.check : null,
                      size: 16,
                      color: Palette.mainRed,
                    ),
                    const SizedBox(width: 8),
                    const Text('전체'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'completed',
                child: Row(
                  children: [
                    Icon(
                      _filterStatus == 'completed' ? Icons.check : null,
                      size: 16,
                      color: Palette.mainRed,
                    ),
                    const SizedBox(width: 8),
                    const Text('완료된 일'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'pending',
                child: Row(
                  children: [
                    Icon(
                      _filterStatus == 'pending' ? Icons.check : null,
                      size: 16,
                      color: Palette.mainRed,
                    ),
                    const SizedBox(width: 8),
                    const Text('미완료 일'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 루틴 완료 처리
  Future<void> _completeRoutineItem(Map<String, dynamic> item, int itemIndex) async {
    if (_currentChildId == null || _currentRecId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('로그인이 필요합니다.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final title = item['title'] as String? ?? '';
    final time = item['time'] as String? ?? '';
    final tip = item['tip'] as String? ?? item['content'] as String?;
    final isPackageActivity = item['isPackageActivity'] as bool? ?? false;
    final currentDone = item['done'] as bool? ?? false;
    final newDone = !currentDone;

    // 완료 팝업 표시 (완료하는 경우만)
    if (newDone) {
      TodoCompletionPopup.show(
        context,
        title: title,
        tip: tip,
        isPackageActivity: isPackageActivity,
        onConfirm: () async {
          await _updateRoutineCompletion(item, itemIndex, newDone, time);
        },
        onCancel: () {
          // 취소 시 아무것도 하지 않음
        },
      );
    } else {
      // 미완료로 변경하는 경우 바로 처리
      await _updateRoutineCompletion(item, itemIndex, newDone, time);
    }
  }

  /// 루틴 완료 상태 업데이트 및 포인트 적립
  Future<void> _updateRoutineCompletion(
    Map<String, dynamic> item,
    int itemIndex,
    bool completed,
    String time,
  ) async {
    if (_currentChildId == null || _currentRecId == null) return;

    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
      
      // Provider에서 완료 상태 업데이트
      final todoProvider = Provider.of<TodoProvider>(context, listen: false);
      todoProvider.toggleRoutineItemDone(itemIndex);

      // Firestore에 완료 상태 저장 (루틴인 경우만)
      if (item['isRoutine'] == true) {
        await _routineRepo.updateRoutineItemCompletion(
          childId: _currentChildId!,
          date: dateStr,
          itemIndex: itemIndex,
          completed: completed,
        );

        // 포인트 적립 (완료하는 경우만)
        if (completed) {
          final user = FirebaseAuth.instance.currentUser;
          if (user != null) {
            try {
              final result = await _todoAiRepo.checkRoutine(
                recId: _currentRecId!,
                time: time,
                completed: completed,
                userId: user.uid,
              );

              if (mounted) {
                final addedPoint = result['addedPoint'] as int? ?? 0;
                final totalPoints = result['totalPoints'] as int? ?? 0;
                
                // 포인트 적립 애니메이션 표시
                PointsEarnedAnimation.show(
                  context,
                  points: addedPoint,
                  totalPoints: totalPoints,
                );
                
                // SnackBar도 함께 표시 (선택사항)
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('완료되었습니다! +${addedPoint}P (총 ${totalPoints}P)'),
                    backgroundColor: Palette.mainRed,
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            } catch (e) {
              print('❌ [TodoPage] 포인트 적립 실패: $e');
              // 포인트 적립 실패해도 완료 상태는 저장되었으므로 성공 메시지 표시
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('완료되었습니다! (포인트 적립 실패)'),
                    backgroundColor: Palette.mainRed,
                  ),
                );
              }
            }
          }
        } else {
          // 미완료로 변경한 경우
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('미완료로 변경되었습니다.'),
                backgroundColor: Palette.greyText,
              ),
            );
          }
        }
      } else {
        // 일반 투두인 경우
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(completed ? '완료되었습니다!' : '미완료로 변경되었습니다.'),
              backgroundColor: completed ? Palette.mainRed : Palette.greyText,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ [TodoPage] 완료 상태 업데이트 실패: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('업데이트 실패: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showOrGenerateExplanation(Map<String, dynamic> todo) async {
    final title = todo['title'] as String? ?? '';
    final details = todo['details'] as Map<String, dynamic>?;
    
    // 설명이 있으면 바로 보기
    if (details != null && details.isNotEmpty) {
      AppTransitions.scale(
        context,
        TaskDetailPage(
          taskTitle: title,
          details: details,
        ),
      );
      return;
    }
    
    // 설명이 없으면 생성
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'AI가 설명을 생성하고 있어요...',
                    style: TextStyle(fontFamily: AppFonts.primaryFont),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    
    try {
      final newDetails = await _todoAiRepo.explainTaskDetailed(task: title);
      
      // 설명 업데이트 (모든 일정이 루틴이므로 routineItems에서 찾기)
      final todoProvider = context.read<TodoProvider>();
      final routineIndex = todoProvider.routineItems.indexWhere(
        (item) => item['title'] == title,
      );
      if (routineIndex >= 0) {
        todoProvider.updateRoutineItemDetails(routineIndex, newDetails);
      }
      
      if (mounted) {
        Navigator.pop(context); // 로딩 다이얼로그 닫기
        AppTransitions.scale(
          context,
          TaskDetailPage(
            taskTitle: title,
            details: newDetails,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // 로딩 다이얼로그 닫기
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('설명 생성 실패: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showActivityDetail(BuildContext context, Map<String, dynamic> item) {
    // activityDetails가 있으면 모달 표시
    final activityDetails = item['activityDetails'] as Map<String, dynamic>?;
    if (activityDetails != null) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) => ActivityDetailModal(
          todo: item,
          ownerUid: '', // 투두 페이지에서는 ownerUid가 필요 없을 수 있음
          activityDetails: activityDetails,
        ),
      );
    }
  }

  Widget _buildScheduleList() {
    return Consumer<TodoProvider>(
      builder: (context, todoProvider, _) {
            if (_isLoadingRoutine && todoProvider.routineItems.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            // Firestore에서 로드한 루틴 추천 데이터만 사용 (모든 일정이 팩 기반)
            final routineItems = todoProvider.routineItems.map((item) {
              return {
                ...item,
                'isRoutine': true,
              };
            }).toList();
            
            final allItems = routineItems;
        
        // 루틴 데이터가 없으면 빈 화면 또는 기본 메시지 표시
        if (allItems.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: Palette.greyText),
                  const SizedBox(height: 16),
                  Text(
                    DateFormat('M월 d일', 'ko_KR').format(_selectedDate) == DateFormat('M월 d일', 'ko_KR').format(DateTime.now())
                        ? '오늘의 일정이 없습니다'
                        : '${DateFormat('M월 d일', 'ko_KR').format(_selectedDate)} 일정이 없습니다',
                    style: TextStyle(
                      fontSize: 16,
                      color: Palette.greyText,
                      fontFamily: AppFonts.primaryFont,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '계획 생성하기 버튼을 눌러\n오늘의 하루 일정을 만들어보세요',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Palette.greyText,
                      fontFamily: AppFonts.primaryFont,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _requestRoutineRecommendation,
                    icon: _isLoading 
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome, size: 20),
                    label: Text(
                      _isLoading ? '일정 생성 중...' : '계획 생성하기',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        fontFamily: AppFonts.primaryFont,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.mainRed,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // 선택된 부모에 따라 필터링
        var filteredItems = _filterItemsByParent(allItems);

        // 완료 상태 필터링
        if (_filterStatus != null) {
          filteredItems = filteredItems.where((item) {
            final done = item['done'] as bool? ?? false;
            if (_filterStatus == 'completed') {
              return done;
            } else if (_filterStatus == 'pending') {
              return !done;
            }
            return true;
          }).toList();
        }

        // 패키지 ID를 한글 이름으로 변환
        final packageIdToName = {
          'montessori': '몬테소리 팩',
          'attachment': '애착 육아 팩',
          'autonomy': '자율 존중 팩',
          'working_parent': '맞벌이 부모 팩',
          'working_mom_dad': '워킹맘&대디 팩',
          'grandparents': '조부모 돌봄 팩',
          'picky_eating': '편식 해결 팩',
          'separation_anxiety': '분리 불안 팩',
          'development_delay': '발달 지연 케어 팩',
        };
        
        final packageNames = todoProvider.selectedPackages
            .map((id) => packageIdToName[id] ?? id)
            .toList();

        return Builder(
          builder: (context) {
            final screenWidth = MediaQuery.of(context).size.width;
            final isSmallScreen = screenWidth < 600;
            
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(
                top: isSmallScreen ? 8 : 12,
                bottom: isSmallScreen ? 16 : 24,
                left: isSmallScreen ? 12 : 24,
                right: isSmallScreen ? 12 : 24,
              ),
              itemCount: filteredItems.length + (packageNames.isNotEmpty ? 1 : 0),
              itemBuilder: (context, index) {
                      // 첫 번째 아이템이 패키지 헤더인 경우
                      if (index == 0 && packageNames.isNotEmpty) {
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: 12,
                            top: 8,
                            left: isSmallScreen ? 0 : 0,
                            right: isSmallScreen ? 0 : 0,
                          ),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isSmallScreen ? 10 : 14,
                              vertical: isSmallScreen ? 8 : 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF4F2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Palette.mainRed.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.auto_awesome,
                                  size: 20,
                                  color: Palette.mainRed,
                                ),
                                SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    '${packageNames.join(" + ")}으로 생성된 일정',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Palette.mainRed,
                                      fontFamily: AppFonts.primaryFont,
                                    ),
                                    softWrap: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      
                      // 실제 아이템 인덱스 조정
                      final itemIndex = packageNames.isNotEmpty ? index - 1 : index;
                      final item = filteredItems[itemIndex];
                      
                      // routineItems에서의 인덱스 찾기
                      final itemIndexInRoutine = todoProvider.routineItems.indexWhere(
                        (routineItem) => routineItem['time'] == item['time'] && routineItem['title'] == item['title'],
                      );
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: GestureDetector(
                          onTap: () {
                            if (itemIndexInRoutine >= 0) {
                              _completeRoutineItem(item, itemIndexInRoutine);
                            }
                          },
                          child: _buildTodoCard(item, itemIndexInRoutine >= 0 ? itemIndexInRoutine : 0),
                        ),
                      );
                    },
                  );
                },
              );
      },
    );
  }

  Widget _buildTodoCard(Map<String, dynamic> item, int itemIndex) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    
    final time = item['time'] as String? ?? '시간 미정';
    final title = item['title'] as String? ?? '';
    final content = item['content'] as String? ?? title;
    final hashtags = item['hashtags'] as List<String>? ?? [];
    final icon = item['icon'] as IconData? ?? Icons.check_circle_outline;
    final color = item['color'] as Color? ?? Colors.white;
    final done = item['done'] as bool? ?? false;
    final isPackageActivity = item['isPackageActivity'] as bool? ?? false;
    final activityDetails = item['activityDetails'] as Map<String, dynamic>?;
    final details = item['details'] as Map<String, dynamic>?;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 시간
        SizedBox(
          width: isSmallScreen ? 50 : 64,
          child: Text(
            time,
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : 16,
              fontWeight: FontWeight.w300,
              fontFamily: AppFonts.primaryFont,
              color: Palette.greyText,
            ),
          ),
        ),
        // 카드
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: done 
                  ? Palette.mainRed.withOpacity(0.1) // 완료한 일은 연한 빨간색 배경 (색 채움)
                  : isPackageActivity
                      ? const Color(0xFFFFF4F2) // 패키지 활동은 분홍색 배경
                      : color,
              borderRadius: BorderRadius.circular(16),
              border: isPackageActivity
                  ? Border.all(
                      color: Palette.mainRed,
                      width: 2,
                    )
                  : done
                      ? Border.all(
                          color: Palette.mainRed.withOpacity(0.3),
                          width: 1.5,
                        )
                  : null, // 완료된 일정은 테두리 추가
            ),
            padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: isSmallScreen ? 18 : 20, color: Palette.greyText),
                    SizedBox(width: isSmallScreen ? 6 : 8),
                    // 패키지 활동인 경우 배지 표시
                    if (isPackageActivity)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Palette.mainRed.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '팩',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            fontFamily: AppFonts.primaryFont,
                            color: Palette.mainRed,
                          ),
                        ),
                      ),
                    if (isPackageActivity) const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 16 : 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: AppFonts.primaryFont,
                          color: done 
                              ? Palette.mainRed.withOpacity(0.7) // 완료 시 빨간색 계열로 변경
                              : Palette.black,
                          // 완료 시 취소선 제거, 색상만 변경
                        ),
                      ),
                    ),
                    // 모든 일정에 AI 설명 생성/보기 버튼 표시
                    IconButton(
                      icon: Icon(
                        details != null ? Icons.info_outline : Icons.auto_awesome_outlined,
                        size: isSmallScreen ? 18 : 20,
                        color: details != null ? Palette.mainRed : Palette.greyText,
                      ),
                      onPressed: () => _showOrGenerateExplanation(item),
                      tooltip: details != null ? '설명 보기' : 'AI 설명 생성',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    // 팩으로 추가된 활동만 물음표 아이콘 표시 (기존 기능 유지)
                    if (isPackageActivity && activityDetails != null)
                      IconButton(
                        icon: Icon(
                          Icons.help_outline,
                          size: isSmallScreen ? 18 : 20,
                          color: Palette.mainRed,
                        ),
                        onPressed: () => _showActivityDetail(context, item),
                        tooltip: '상세 보기',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert,
                        size: isSmallScreen ? 16 : 18,
                        color: Palette.greyText,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onSelected: (value) {
                        if (value == 'delete') {
                          _showDeleteConfirmDialog(item, itemIndex);
                        } else if (value == 'edit') {
                          _showEditDialog(item, itemIndex);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 18, color: Palette.greyText),
                              SizedBox(width: 8),
                              Text('수정'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                              const SizedBox(width: 8),
                              Text(
                                '삭제',
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: isSmallScreen ? 4 : 6),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 15 : 16,
                    fontFamily: AppFonts.primaryFont,
                    color: Palette.black,
                  ),
                ),
                if (hashtags.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: hashtags.map((tag) {
                      return Text(
                        tag,
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: AppFonts.primaryFont,
                          color: Palette.mainRed,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 삭제 확인 다이얼로그
  void _showDeleteConfirmDialog(Map<String, dynamic> item, int itemIndex) {
    final title = item['title'] as String? ?? '';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('삭제 확인'),
        content: Text('"$title"을(를) 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteRoutineItem(item, itemIndex);
            },
            child: const Text(
              '삭제',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// 시간 문자열을 분으로 변환
  int _timeToMinutes(String timeStr) {
    final match = RegExp(r'(\d{1,2})[:시](\d{1,2})?').firstMatch(timeStr);
    if (match == null) return 0;
    final hour = int.tryParse(match.group(1) ?? '') ?? 0;
    final minute = int.tryParse(match.group(2) ?? '') ?? 0;
    return hour * 60 + minute;
  }

  /// 비어있는 시간대 가져오기 (현재 수정 중인 아이템 제외)
  Future<List<TimeOfDay>> _getAvailableTimeSlots(String excludeTime, String excludeTitle) async {
    if (_currentChildId == null) return [];

    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
      
      // 선택된 날짜의 루틴 가져오기
      final routineData = await _routineRepo.getRoutineRecommendation(
        childId: _currentChildId!,
        date: dateStr,
      );

      // 사용 중인 시간대 추출 (현재 수정 중인 아이템 제외)
      Set<int> usedMinutes = {};
      if (routineData != null && routineData['items'] != null) {
        final items = routineData['items'] as List<dynamic>;
        for (var item in items) {
          final timeStr = (item['time'] ?? '').toString();
          final titleStr = (item['title'] ?? '').toString();
          // 현재 수정 중인 아이템은 제외
          if (timeStr == excludeTime && titleStr == excludeTitle) continue;
          if (timeStr.isNotEmpty) {
            final minutes = _timeToMinutes(timeStr);
            if (minutes > 0) {
              usedMinutes.add(minutes);
            }
          }
        }
      }

      // 비어있는 시간대 생성 (오전 6시부터 오후 10시까지, 30분 단위)
      List<TimeOfDay> availableSlots = [];
      
      for (int hour = 6; hour < 22; hour++) {
        for (int minute = 0; minute < 60; minute += 30) {
          final slotMinutes = hour * 60 + minute;
          if (!usedMinutes.contains(slotMinutes)) {
            availableSlots.add(TimeOfDay(hour: hour, minute: minute));
          }
        }
      }

      return availableSlots;
    } catch (e) {
      print('❌ [TodoPage] 비어있는 시간대 가져오기 실패: $e');
      return [];
    }
  }

  /// 수정 다이얼로그 (제목 + 시간 한 번에)
  Future<void> _showEditDialog(Map<String, dynamic> item, int itemIndex) async {
    final currentTitle = item['title'] as String? ?? '';
    final currentTimeStr = item['time'] as String? ?? '';
    
    // 현재 시간을 TimeOfDay로 변환
    TimeOfDay? currentTime;
    if (currentTimeStr.isNotEmpty) {
      final match = RegExp(r'(\d{1,2})[:시](\d{1,2})?').firstMatch(currentTimeStr);
      if (match != null) {
        final hour = int.tryParse(match.group(1) ?? '') ?? 0;
        final minute = int.tryParse(match.group(2) ?? '') ?? 0;
        currentTime = TimeOfDay(hour: hour, minute: minute);
      }
    }
    
    final TextEditingController titleController = TextEditingController(text: currentTitle);
    TimeOfDay? selectedTime = currentTime;

    if (!mounted) return;
    
    // 비어있는 시간대 가져오기 (현재 수정 중인 아이템 제외)
    final availableSlots = await _getAvailableTimeSlots(currentTimeStr, currentTitle);
    
    // 다이얼로그 표시
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('일정 수정'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 제목 입력
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: '제목',
                    hintText: '제목을 입력하세요',
                    border: OutlineInputBorder(),
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                // 시간 선택
                Text(
                  '시간',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: AppFonts.primaryFont,
                    color: Palette.black,
                  ),
                ),
                const SizedBox(height: 8),
                if (availableSlots.isNotEmpty) ...[
                  // 비어있는 시간대 선택
                  Container(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: GridView.builder(
                      shrinkWrap: true,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 2.5,
                      ),
                      itemCount: availableSlots.length,
                      itemBuilder: (context, index) {
                        final slot = availableSlots[index];
                        final isSelected = selectedTime?.hour == slot.hour &&
                            selectedTime?.minute == slot.minute;
                        final isCurrentTime = currentTime?.hour == slot.hour &&
                            currentTime?.minute == slot.minute;
                        
                        return GestureDetector(
                          onTap: () {
                            setDialogState(() {
                              selectedTime = slot;
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Palette.mainRed
                                  : isCurrentTime
                                      ? Palette.greyBackground
                                      : Colors.white,
                              border: Border.all(
                                color: isSelected
                                    ? Palette.mainRed
                                    : isCurrentTime
                                        ? Palette.greyBorder
                                        : Palette.greyBorder,
                                width: isSelected ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                '${slot.hour.toString().padLeft(2, '0')}:${slot.minute.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontFamily: AppFonts.primaryFont,
                                  color: isSelected
                                      ? Palette.background
                                      : Palette.black,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: selectedTime ?? TimeOfDay.now(),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: ColorScheme.light(
                                primary: Palette.mainRed,
                                onPrimary: Palette.background,
                                onSurface: Palette.black,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        setDialogState(() {
                          selectedTime = picked;
                        });
                      }
                    },
                    icon: const Icon(Icons.access_time, color: Palette.mainRed, size: 18),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Palette.mainRed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    label: Text(
                      '직접 입력',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 12,
                        color: Palette.mainRed,
                      ),
                    ),
                  ),
                ] else ...[
                  // 비어있는 시간대가 없으면 기본 시간 선택기만 제공
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: selectedTime ?? TimeOfDay.now(),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: ColorScheme.light(
                                primary: Palette.mainRed,
                                onPrimary: Palette.background,
                                onSurface: Palette.black,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        setDialogState(() {
                          selectedTime = picked;
                        });
                      }
                    },
                    icon: const Icon(Icons.access_time, color: Palette.mainRed, size: 18),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Palette.mainRed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    label: Text(
                      selectedTime == null
                          ? '시간 선택'
                          : '${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 12,
                        color: Palette.mainRed,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: () {
                final newTitle = titleController.text.trim();
                if (newTitle.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('제목을 입력해주세요.')),
                  );
                  return;
                }
                if (selectedTime == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('시간을 선택해주세요.')),
                  );
                  return;
                }
                final newTime = '${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}';
                Navigator.pop(context, {
                  'title': newTitle,
                  'time': newTime,
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Palette.mainRed,
                foregroundColor: Palette.background,
              ),
              child: const Text('수정'),
            ),
          ],
        ),
      ),
    );

    if (result != null && mounted) {
      _updateRoutineItem(item, itemIndex, result['title'] as String, result['time'] as String);
    }
  }

  /// 루틴 아이템 수정 (제목 + 시간)
  Future<void> _updateRoutineItem(Map<String, dynamic> item, int itemIndex, String newTitle, String newTime) async {
    if (_currentChildId == null) return;
    
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
      final todoProvider = Provider.of<TodoProvider>(context, listen: false);
      
      // Firestore에서 수정
      await _routineRepo.updateRoutineItem(
        childId: _currentChildId!,
        date: dateStr,
        itemIndex: itemIndex,
        newTitle: newTitle,
        newTime: newTime,
      );
      
      // Provider 새로고침
      await todoProvider.loadRoutineRecommendation(
        childId: _currentChildId!,
        date: dateStr,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('일정이 수정되었습니다.'),
            backgroundColor: Palette.mainRed,
          ),
        );
      }
    } catch (e) {
      print('❌ [TodoPage] 일정 수정 실패: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('수정 실패: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// 루틴 아이템 삭제
  Future<void> _deleteRoutineItem(Map<String, dynamic> item, int itemIndex) async {
    if (_currentChildId == null) return;
    
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
      final todoProvider = Provider.of<TodoProvider>(context, listen: false);
      
      // Firestore에서 삭제
      await _routineRepo.removeRoutineItem(
        childId: _currentChildId!,
        date: dateStr,
        itemIndex: itemIndex,
      );
      
      // Provider에서 삭제
      if (itemIndex >= 0 && itemIndex < todoProvider.routineItems.length) {
        todoProvider.removeRoutineItem(itemIndex);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('삭제되었습니다.'),
            backgroundColor: Palette.greyText,
          ),
        );
      }
    } catch (e) {
      print('❌ [TodoPage] 삭제 실패: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('삭제 실패: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}