import 'package:flutter/material.dart';
import '../theme/palette.dart';
import '../theme/fonts.dart';
import '../utils/page_transitions.dart';
import 'todo/todo_ai_page.dart';
import 'home/home_page.dart';
import 'calendar/calendar_screen.dart';
import 'settings/settings_screen.dart';
import 'counselor/counselor_selection_page.dart';
import '../widgets/calendar_day_item.dart';
import '../widgets/todo_completion_popup.dart';
import 'todo/activity_detail_modal.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  String _selectedParent = 'all'; // 'all', 'mom', 'dad'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Palette.background,
        elevation: 0,
        toolbarHeight: 100,
        title: Padding(
          padding: const EdgeInsets.only(top: 16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '15',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Palette.black,
                  fontFamily: AppFonts.primaryFont,
                ),
              ),
              const SizedBox(width: 12), // 좌우 간격
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '목요일',
                    style: TextStyle(
                      fontSize: 14,
                      color: Palette.greyText,
                      fontFamily: AppFonts.primaryFont,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '6월 2025',
                    style: TextStyle(
                      fontSize: 14,
                      color: Palette.greyText,
                      fontFamily: AppFonts.primaryFont,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(top: 24.0, right: 16.0),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  FadePageRoute(page: const TodoAiPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Palette.buttonBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: Text(
                '+ 계획 추가',
                style: TextStyle(
                  color: Palette.mainRed,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppFonts.primaryFont,
                ),
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          _buildCalendarBar(),
          const SizedBox(height: 12),
          _buildParentSelector(),
          const SizedBox(height: 12),
          Expanded(child: _buildScheduleList()),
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
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const CalendarScreen(),
                direction: SlideDirection.right,
              ),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const HomePage(),
                direction: SlideDirection.left,
              ),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const CounselorSelectionPage(),
                direction: SlideDirection.left,
              ),
            );
          } else if (index == 4) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const SettingsScreen(),
                direction: SlideDirection.left,
              ),
            );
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
    );
  }

  Widget _buildCalendarBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(7, (index) {
          final dates = ['12', '13', '14', '15', '16', '17', '18'];
          final week = ['월', '화', '수', '목', '금', '토', '일'];
          final isSelected = index == 3; // 예: 목요일 선택됨

          return CalendarDayItem(
            date: dates[index],
            week: week[index],
            isSelected: isSelected,
          );
        }),
      ),
    );
  }



  Widget _buildParentSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          const Text(
            '시간',
            style: TextStyle(
              fontSize: 12,
              color: Palette.greyText,
              fontFamily: AppFonts.primaryFont,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              '할 일',
              style: TextStyle(
                fontSize: 12,
                color: Palette.greyText,
                fontFamily: AppFonts.primaryFont,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // 엄마 아이콘
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedParent = _selectedParent == 'mom' ? 'all' : 'mom';
              });
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _selectedParent == 'mom' 
                    ? Palette.mainRed.withOpacity(0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _selectedParent == 'mom' 
                      ? Palette.mainRed
                      : Colors.transparent,
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.person,
                size: 20,
                color: Palette.greyText,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // 아빠 아이콘
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedParent = _selectedParent == 'dad' ? 'all' : 'dad';
              });
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _selectedParent == 'dad' 
                    ? Palette.mainRed.withOpacity(0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _selectedParent == 'dad' 
                      ? Palette.mainRed
                      : Colors.transparent,
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.person_outline,
                size: 20,
                color: Palette.greyText,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // 필터 아이콘
          IconButton(
            icon: const Icon(Icons.more_vert, size: 20, color: Palette.greyText),
            onPressed: () {
              // 필터 메뉴 표시
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  void _showCompletionPopup(String title) {
    TodoCompletionPopup.show(
      context,
      title: title,
      onConfirm: () {
        // TODO: Firestore에 완료 상태 업데이트
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('완료되었습니다!')),
        );
      },
    );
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
    final allItems = [
      {
        'time': '07:00',
        'title': '기상 & 기저귀 갈기',
        'content': '아이가 깼어요 😊 기저귀를 갈아주세요.',
        'hashtags': ['#기본적인 시작 루틴'],
        'parent': 'all',
        'icon': Icons.access_time,
        'color': Palette.mealBox,
        'done': false,
        'isPackageActivity': false,
      },
      {
        'time': '07:30',
        'title': '아침 이유식',
        'content': '아침 식사 시간이에요. 새로운 재료는 하루 한 번만 시도해요.',
        'hashtags': ['#식습관 안정화'],
        'parent': 'mom',
        'icon': Icons.restaurant,
        'color': Palette.mealBox,
        'done': false,
        'isPackageActivity': false,
      },
      {
        'time': '09:00',
        'title': '실생활 활동: 물 따라보기',
        'content': '손-눈 협응과 감각 탐색을 경험해요.',
        'hashtags': ['#발달 자극', '#몬테소리'],
        'parent': 'dad',
        'icon': Icons.toys,
        'color': Palette.washBox,
        'done': false,
        'isPackageActivity': true, // 팩으로 추가된 활동
        'activityDetails': {
          'category': '몬테소리',
          'purpose': '손-눈 협응과 감각 탐색을 경험해요.\n12개월은 \'완벽한 따르기\'보다 시도 자체가 핵심!',
          'materials': '얕은 트레이, 플라컵 2개, 아주 소량의 물,\n작은 스폰지·수건',
          'method': '1. 보호자 시범: 컵에서 컵으로 천천히 따르기(소량)\n2. 아이 손 위에 보호자 손을 얹어 함께 기울여 본다\n3. 흘러도 괜찮다 말하고 스폰지로 물 흡수→짜보기 까지 연결',
          'conversation': '"소리 들어봐! 시원하지?" "이번엔 같이 기울여볼까?"',
          'development': '소근육·압조절·감각통합·인과관계 이해',
          'record': '보조 붓기/스폰지 짜기 성공(Ο/Δ/Χ)\n흘림에도 정서 안정(O/X)',
        },
      },
      {
        'time': '10:00',
        'title': '낮잠 (1~1.5시간)',
        'content': '충분한 수면으로 피로를 회복해요.',
        'hashtags': ['#피로회복'],
        'parent': 'all',
        'icon': Icons.bedtime,
        'color': Palette.schoolBox,
        'done': true, // 완료된 예시
        'isPackageActivity': false,
      },
      {
        'time': '12:00',
        'title': '점심 이유식',
        'content': '점심 식사 시간이에요. 새로운 식감을 하루 한 번만 시도해요.',
        'hashtags': ['#성장/영양'],
        'parent': 'mom',
        'icon': Icons.restaurant,
        'color': Palette.mealBox,
        'done': false,
        'isPackageActivity': false,
      },
      {
        'time': '18:30',
        'title': '목욕 & 양치놀이',
        'content': '저녁 활동을 마무리하며 목욕해 주세요',
        'hashtags': ['#면역/위생 습관'],
        'parent': 'dad',
        'icon': Icons.bathtub,
        'color': Palette.washBox,
        'done': false,
        'isPackageActivity': false,
      },
      {
        'time': '19:30',
        'title': '책 읽기 & 차분한 놀이',
        'content': '짧은 그림책을 읽어주며 차분히 마무리해요',
        'hashtags': ['#언어 발달', '#정서 안정'],
        'parent': 'all',
        'icon': Icons.menu_book,
        'color': Palette.schoolBox,
        'done': false,
        'isPackageActivity': false,
      },
      {
        'time': '20:00',
        'title': '취침 준비',
        'content': '잠자기 전 차분한 분위기를 만들어주세요',
        'hashtags': ['#수면유도'],
        'parent': 'all',
        'icon': Icons.bed,
        'color': Palette.schoolBox,
        'done': false,
        'isPackageActivity': false,
      },
      {
        'time': '21:00',
        'title': '취침',
        'content': '오늘 하루가 끝났어요 아기를 재워주세요',
        'hashtags': ['#마무리'],
        'parent': 'all',
        'icon': Icons.nightlight,
        'color': Palette.schoolBox,
        'done': false,
        'isPackageActivity': false,
      },
    ];

    // 선택된 부모에 따라 필터링
    final filteredItems = _selectedParent == 'all'
        ? allItems
        : allItems.where((item) {
            final parent = item['parent'] as String;
            return parent == 'all' || parent == _selectedParent;
          }).toList();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: filteredItems.length,
      itemBuilder: (context, index) {
        final item = filteredItems[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: GestureDetector(
            onTap: () => _showCompletionPopup(item['title'] as String),
            child: _buildTodoCard(item),
          ),
        );
      },
    );
  }

  Widget _buildTodoCard(Map<String, dynamic> item) {
    final time = item['time'] as String;
    final title = item['title'] as String;
    final content = item['content'] as String;
    final hashtags = item['hashtags'] as List<String>;
    final icon = item['icon'] as IconData;
    final color = item['color'] as Color;
    final done = item['done'] as bool? ?? false;
    final isPackageActivity = item['isPackageActivity'] as bool? ?? false;
    final activityDetails = item['activityDetails'] as Map<String, dynamic>?;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 시간
        SizedBox(
          width: 64,
          child: Text(
            time,
            style: TextStyle(
              fontSize: 12,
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
                  ? const Color(0xFFFFF0F0) // 완료한 일은 핑크색 배경
                  : color,
              borderRadius: BorderRadius.circular(16),
              border: isPackageActivity
                  ? Border.all(
                      color: Palette.mainRed,
                      width: 2,
                    )
                  : null, // 팩으로 추가된 것은 테두리 표시
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 20, color: Palette.greyText),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: AppFonts.primaryFont,
                          color: done ? Palette.greyText : Palette.black,
                          decoration: done 
                              ? TextDecoration.lineThrough 
                              : TextDecoration.none,
                        ),
                      ),
                    ),
                    // 팩으로 추가된 활동만 물음표 아이콘 표시
                    if (isPackageActivity && activityDetails != null)
                      IconButton(
                        icon: const Icon(Icons.help_outline, size: 20, color: Palette.mainRed),
                        onPressed: () => _showActivityDetail(context, item),
                        tooltip: '상세 보기',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    IconButton(
                      icon: const Icon(Icons.more_vert, size: 18, color: Palette.greyText),
                      onPressed: () {
                        // 추가 옵션 메뉴
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 13,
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
}