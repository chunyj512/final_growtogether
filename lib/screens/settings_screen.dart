import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/palette.dart';
import '../theme/fonts.dart';
import '../utils/page_transitions.dart';
import '../services/auth_service.dart';
import 'package_selection_screen.dart';
import '../data/package_data.dart';
import 'home_page.dart';
import 'calendar_screen.dart';
import 'todo_page.dart';
import 'counselor_selection_page.dart';
import 'connect_partner_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? inviteCode;
  String? spouseName;
  String? userName;
  String? userEmail;
  String? appliedPackage = '맞벌이 부모 팩'; // 현재 적용된 팩 (임시 데이터)
  int points = 340; // 보유 포인트 (임시 데이터)
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        final data = doc.data();
        if (data != null && mounted) {
          setState(() {
            inviteCode = data['inviteCode'] as String?;
            spouseName = data['spouseName'] as String?;
            userName = data['name'] as String?;
            userEmail = FirebaseAuth.instance.currentUser?.email;
          });
        }
      } catch (e) {
        print('사용자 데이터 로드 실패: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final childName = '하린';
    final childAge = '21개월';
    final childGender = '여아';
    final childFeature = '요즘 숟가락을 스스로 잡아요!';

    return Scaffold(
      backgroundColor: Palette.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Palette.black, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          '마이페이지',
          style: TextStyle(
            fontFamily: AppFonts.primaryFont,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Palette.black,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            // 사용자 정보 카드
            _buildUserInfoCard(userName ?? '사용자', userEmail ?? 'user@example.com'),
            const SizedBox(height: 16),
            // 부부 연결 카드
            _buildPartnerConnectionCard(),
            const SizedBox(height: 16),
            // 아이 정보 카드
            _buildChildInfoCard(childName, childAge, childGender, childFeature),
            const SizedBox(height: 16),
            // 확장팩 관리 카드
            _buildPackageCard(appliedPackage),
            const SizedBox(height: 16),
            // 포인트/프리미엄 카드
            _buildPointsCard(points),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 4,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Palette.mainRed,
        unselectedItemColor: Palette.greyText,
        onTap: (index) {
          if (index == 4) return; // 현재 화면
          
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
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const CounselorSelectionPage(),
                direction: SlideDirection.right,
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

  Widget _buildUserInfoCard(String name, String email) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // 프로필 사진
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE8E8),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, color: Palette.mainRed, size: 30),
          ),
          const SizedBox(width: 16),
          // 이름과 이메일
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Palette.black,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text('🌱', style: TextStyle(fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 14,
                    color: Palette.greyText,
                  ),
                ),
              ],
            ),
          ),
          // 로그아웃 버튼
          OutlinedButton(
            onPressed: () async {
              await _authService.logout();
              // AuthGate가 자동으로 StartScreen으로 이동시킴
              // Navigator는 필요 없음 (AuthGate가 처리)
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.grey[300]!),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              '로그아웃',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 12,
                color: Palette.greyText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartnerConnectionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '부부 연결',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Palette.black,
                ),
              ),
              if (spouseName == null)
                OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ConnectPartnerScreen()),
                    ).then((_) {
                      _loadUserData(); // 연결 후 데이터 새로고침
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Palette.mainRed),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    '배우자 연결하기',
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 12,
                      color: Palette.mainRed,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (spouseName != null)
            Text(
              '연결된 배우자: $spouseName',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 14,
                color: Palette.black,
              ),
            )
          else
            Text(
              '배우자가 연결되지 않았습니다',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 14,
                color: Palette.greyText,
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4F2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '내 초대코드',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 12,
                          color: Palette.greyText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            inviteCode ?? '로딩 중...',
                            style: TextStyle(
                              fontFamily: AppFonts.primaryFont,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Palette.mainRed,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              if (inviteCode != null) {
                                Clipboard.setData(ClipboardData(text: inviteCode!));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('초대코드가 복사되었습니다: $inviteCode'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                            child: Icon(
                              Icons.copy,
                              size: 18,
                              color: Palette.greyText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChildInfoCard(String name, String age, String gender, String feature) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '아이 정보',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Palette.black,
                ),
              ),
              OutlinedButton(
                onPressed: () {
                  // 정보 수정 페이지로 이동
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: const Color(0xFFFFE8E8)),
                  backgroundColor: const Color(0xFFFFF4F2),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  '정보 수정',
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 12,
                    color: Palette.mainRed,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$name·$age $gender',
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 16,
              color: Palette.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '"$feature"',
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 14,
              color: Palette.greyText,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPackageCard(String? packageName) {
    final packageData = packageName != null 
        ? PackageData.getPackageDetails()[packageName] 
        : null;
    final packageIcon = packageData?['icon'] as String? ?? '⏰';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '확장팩 관리',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Palette.black,
                ),
              ),
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    BottomUpPageRoute(page: const PackageSelectionScreen()),
                  ).then((_) {
                    // 패키지 선택 후 업데이트
                    setState(() {});
                  });
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: const Color(0xFFFFE8E8)),
                  backgroundColor: const Color(0xFFFFF4F2),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '팩 변경하기',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 12,
                        color: Palette.mainRed,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_drop_down, size: 16, color: Palette.mainRed),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (packageName != null)
            Text(
              '현재 적용팩: $packageName $packageIcon',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 14,
                color: Palette.black,
              ),
            )
          else
            Text(
              '적용된 팩이 없습니다',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 14,
                color: Palette.greyText,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            '다음 일정 생성 시 팩이 반영됩니다.',
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 12,
              color: Palette.greyText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPointsCard(int points) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '포인트 / 프리미엄',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Palette.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '보유 포인트: ${points}P',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 14,
                  color: Palette.black,
                ),
              ),
            ],
          ),
          OutlinedButton(
            onPressed: () {
              // 포인트 모으러 가기 페이지로 이동
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.grey[300]!),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              '포인트 모으러 가기',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 12,
                color: Palette.greyText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
