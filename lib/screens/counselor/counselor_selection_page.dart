import 'package:flutter/material.dart';
import '../../theme/palette.dart';
import '../../utils/page_transitions.dart';
import '../home/home_page.dart';
import '../calendar/calendar_screen.dart';
import '../todo/todo_page.dart';
import '../settings/settings_screen.dart';
import 'counselor_1_page.dart';
import 'counselor_2_page.dart';
import 'counselor_3_page.dart';

class CounselorSelectionPage extends StatelessWidget {
  const CounselorSelectionPage({super.key});

  Widget buildProfileCard({
    required String imagePath,
    required String name,
    required String description,
    required List<String> hashtags,
    required String quote,
    required BuildContext context,
    required Widget targetPage,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundImage: AssetImage(imagePath),
                radius: 24,
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4.0),
                    Text(description, style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 10.0),
          Wrap(
            spacing: 6,
            children: hashtags.map((tag) => Text(
              "#${tag}",
              style: TextStyle(color: Colors.deepOrangeAccent, fontSize: 12),
            )).toList(),
          ),
          const SizedBox(height: 10.0),
          Divider(color: Colors.grey[300]),
          const SizedBox(height: 10.0),
          Text(
            "\"$quote\"",
            style: TextStyle(
              color: Colors.grey[800],
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16.0),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  SlidePageRoute(
                    page: targetPage,
                    direction: SlideDirection.left,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFFCE9E6),
                foregroundColor: Colors.deepOrange,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text("같이 해볼래요", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '누구랑 같이 키워볼까요?',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
              child: Text(
                'AI는 언제든 바뀔 수 있어요.\n먼저 마음에 드는 친구부터 시작해볼까요?',
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
            ),
            buildProfileCard(
              imagePath: 'assets/images/counselor_1.png',
              name: '따뜻한 친정엄마',
              description: '감정에 먼저 공감하고, 아이 중심의 부드러운 육아를 추천해요',
              hashtags: ['감정 중심', '실패에 위로', '부드러운 어휘 사용'],
              quote: '괜찮아, 너도 잘하고 있어. 억지로 안 해도 괜찮단다 :)',
              context: context,
              targetPage: const Counselor1Page(),
            ),
            buildProfileCard(
              imagePath: 'assets/images/counselor_2.png',
              name: '조용한 성실맘',
              description: '과하지 않게, 매일매일 반복되는 루틴을 함께 지켜가요.',
              hashtags: ['계획 중심', '공감보다는 팁 위주'],
              quote: '하루에 세 가지만 해도 충분해요. 규칙이 아이를 편하게 해줘요.',
              context: context,
              targetPage: const Counselor2Page(),
            ),
            buildProfileCard(
              imagePath: 'assets/images/counselor_3.png',
              name: '차분한 상담선생님',
              description: '정답은 몰라도, 흐름은 알 수 있어요. 루틴과 구조를 함께 만들어가는 육아 조력자예요.',
              hashtags: ['육아 원리 제시', '부모와 아이를 함께 보는 시야'],
              quote: '아이 반응은 예민한 흐름일 수 있어요. 안정 루틴을 잡아볼까요?',
              context: context,
              targetPage: const Counselor3Page(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Palette.mainRed,
        unselectedItemColor: Palette.greyText,
        onTap: (index) {
          if (index == 3) return; // 현재 화면
          
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const CalendarScreen(),
                direction: SlideDirection.right,
              ),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const TodoPage(),
                direction: SlideDirection.right,
              ),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const HomePage(),
                direction: SlideDirection.right,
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
}