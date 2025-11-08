import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:growtogether/screens/todo/todo_page.dart';
import 'package:growtogether/screens/home/home_page.dart';
import 'package:growtogether/screens/settings/settings_screen.dart';
import 'package:growtogether/screens/diary/diary_point_confirm_screen.dart';
import 'package:growtogether/screens/counselor/counselor_selection_page.dart';
import 'package:growtogether/screens/diary/diary_detail_screen.dart';
import 'package:growtogether/repos/diary_repo.dart';
import 'package:growtogether/utils/page_transitions.dart';
import 'package:growtogether/providers/partner_provider.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({Key? key}) : super(key: key);

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final DiaryRepo _diaryRepo = DiaryRepo();
  Set<String> _diaryDates = {}; // 일기가 있는 날짜들 (YYYY-MM-DD 형식)

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadDiaryDatesForMonth(_focusedDay.year, _focusedDay.month);
  }

  /// 해당 월의 일기 목록 로드
  Future<void> _loadDiaryDatesForMonth(int year, int month) async {
    try {
      final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
      final dates = await _diaryRepo.getDiaryDatesForMonth(
        year, 
        month, 
        partnerUid: partnerProvider.partnerId,
      );
      if (mounted) {
        setState(() {
          _diaryDates = dates;
        });
      }
    } catch (e) {
      print('❌ [CalendarScreen] 일기 목록 로드 실패: $e');
    }
  }

  /// 날짜 클릭 시 일기 조회
  Future<void> _onDaySelected(DateTime selectedDay, DateTime focusedDay) async {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
    });

    // 일기 조회 (배우자 일기도 포함)
    final date = DateFormat('yyyy-MM-dd').format(selectedDay);
    try {
      final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
      
      if (partnerProvider.isConnected) {
        // 배우자가 있으면 두 일기 모두 조회
        final diaries = await _diaryRepo.getDiariesWithPartner(
          date, 
          partnerUid: partnerProvider.partnerId,
        );
        
        // 자신의 일기를 우선 표시 (없으면 배우자 일기)
        final diary = diaries['myDiary'] ?? diaries['partnerDiary'];
        if (diary != null && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DiaryDetailScreen(diaryData: diary),
            ),
          );
        }
      } else {
        // 배우자가 없으면 자신의 일기만 조회
        final diary = await _diaryRepo.getDiary(date);
        if (diary != null && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DiaryDetailScreen(diaryData: diary),
            ),
          );
        }
      }
    } catch (e) {
      print('❌ [CalendarScreen] 일기 조회 실패: $e');
      // 일기가 없으면 무시 (에러 표시하지 않음)
    }
  }

  @override
  Widget build(BuildContext context) {
    final mainColor = Color(0xFFD26A5C);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 16),
            // month title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back_ios_new_rounded, color: mainColor),
                  onPressed: () {
                    final newFocusedDay = DateTime(_focusedDay.year, _focusedDay.month - 1);
                    setState(() {
                      _focusedDay = newFocusedDay;
                    });
                    _loadDiaryDatesForMonth(newFocusedDay.year, newFocusedDay.month);
                  },
                ),
                Column(
                  children: [
                    Text(
                      '${_focusedDay.month}월',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${_focusedDay.year}',
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(Icons.arrow_forward_ios_rounded, color: mainColor),
                  onPressed: () {
                    final newFocusedDay = DateTime(_focusedDay.year, _focusedDay.month + 1);
                    setState(() {
                      _focusedDay = newFocusedDay;
                    });
                    _loadDiaryDatesForMonth(newFocusedDay.year, newFocusedDay.month);
                  },
                ),
              ],
            ),
            SizedBox(height: 8),
            TableCalendar(
              locale: 'ko_KR',
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                _onDaySelected(selectedDay, focusedDay);
              },
              onPageChanged: (focusedDay) {
                setState(() {
                  _focusedDay = focusedDay;
                });
                _loadDiaryDatesForMonth(focusedDay.year, focusedDay.month);
              },
              headerVisible: false,
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: mainColor),
                ),
                selectedDecoration: BoxDecoration(
                  color: mainColor,
                  shape: BoxShape.circle,
                ),
                defaultTextStyle: TextStyle(
                  color: Colors.black87,
                ),
                selectedTextStyle: TextStyle(
                  color: Colors.white,
                ),
                todayTextStyle: TextStyle(
                  color: Colors.black87,
                ),
                outsideDaysVisible: false,
              ),
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(color: Colors.black87),
                weekendStyle: TextStyle(color: mainColor),
              ),
              eventLoader: (day) {
                // 일기가 있는 날짜면 빈 리스트가 아닌 리스트 반환 (마커 표시용)
                final dateStr = DateFormat('yyyy-MM-dd').format(day);
                return _diaryDates.contains(dateStr) ? [1] : [];
              },
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, date, focusedDay) {
                  final dateStr = DateFormat('yyyy-MM-dd').format(date);
                  final hasDiary = _diaryDates.contains(dateStr);
                  final isToday = isSameDay(date, DateTime.now());
                  final isSelected = isSameDay(date, _selectedDay);
                  
                  // 일기가 있는 날짜는 배경색 추가
                  if (hasDiary && !isSelected && !isToday) {
                    return Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: mainColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${date.day}',
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }
                  return null;
                },
                todayBuilder: (context, date, focusedDay) {
                  final dateStr = DateFormat('yyyy-MM-dd').format(date);
                  final hasDiary = _diaryDates.contains(dateStr);
                  
                  // 오늘 날짜에 일기가 있으면 배경색 추가
                  if (hasDiary) {
                    return Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: mainColor, width: 2),
                        color: mainColor.withOpacity(0.15),
                      ),
                      child: Center(
                        child: Text(
                          '${date.day}',
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }
                  return null;
                },
                selectedBuilder: (context, date, focusedDay) {
                  final dateStr = DateFormat('yyyy-MM-dd').format(date);
                  final hasDiary = _diaryDates.contains(dateStr);
                  
                  // 선택된 날짜에 일기가 있으면 아이콘 추가
                  return Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: mainColor,
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Center(
                          child: Text(
                            '${date.day}',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (hasDiary)
                          Positioned(
                            bottom: 2,
                            child: Icon(
                              Icons.book,
                              size: 10,
                              color: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  );
                },
                markerBuilder: (context, date, events) {
                  // 일기가 있는 날짜에 아이콘 표시 (선택되지 않은 날짜)
                  final dateStr = DateFormat('yyyy-MM-dd').format(date);
                  final isSelected = isSameDay(date, _selectedDay);
                  
                  if (_diaryDates.contains(dateStr) && !isSelected) {
                    return Positioned(
                      bottom: 2,
                      child: Icon(
                        Icons.book,
                        size: 12,
                        color: mainColor,
                      ),
                    );
                  }
                  return SizedBox.shrink();
                },
              ),
            ),
            Expanded(child: Container()), // 이후 일정 리스트 들어갈 부분
            // 일기 생성 버튼
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      FadePageRoute(
                        page: DiaryPointConfirmScreen(
                          selectedDate: _selectedDay,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mainColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    '일기 생성하기 ✨',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0, // 현재 캘린더 페이지라면 0
        selectedItemColor: mainColor,
        unselectedItemColor: Colors.grey[400],
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 0) return; // 현재 화면
          
          if (index == 1) {
            // 체크 (To-do)
            AppNavigator.replaceWith(context, const TodoPage());
          } else if (index == 2) {
            // 홈
            AppNavigator.replaceWith(context, const HomePage());
          } else if (index == 3) {
            // 검색 (AI 상담창)
            AppNavigator.replaceWith(context, const CounselorSelectionPage());
          } else if (index == 4) {
            // 설정
            AppNavigator.replaceWith(context, const SettingsScreen());
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: '캘린더'),
          BottomNavigationBarItem(icon: Icon(Icons.check_box), label: '체크'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '홈'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: '검색'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: '내정보'),
        ],
      ),

    );
  }
}
