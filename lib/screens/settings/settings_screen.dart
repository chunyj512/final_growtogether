import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../utils/page_transitions.dart';
import '../../services/auth_service.dart';
import '../../providers/points_provider.dart';
import '../package/package_selection_screen.dart';
import '../../data/package_data.dart';
import '../home/home_page.dart';
import '../calendar/calendar_screen.dart';
import '../todo/todo_page.dart';
import '../counselor/counselor_selection_page.dart';
import '../partner/connect_partner_screen.dart';
import '../points/points_history_screen.dart';
import '../auth/login_screen.dart';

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
  String? childName;
  DateTime? childBirthDate;
  String? childGender;
  String? childFeature;
  List<String> selectedPackages = []; // 선택된 패키지 목록
  List<String> activeTags = []; // 아이 관심 태그
  String? sleepPattern; // 수면 패턴
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    // 비동기 데이터 로드는 화면이 빌드된 후에 실행
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserData();
    });
  }

  Future<void> _loadUserData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      print('⚠️ [SettingsScreen] 사용자 UID가 없습니다');
      return;
    }
    
    try {
      // 사용자 정보 로드
      try {
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        final userData = userDoc.data();
        if (userData != null && mounted) {
          setState(() {
            inviteCode = userData['inviteCode'] as String?;
            spouseName = userData['spouseName'] as String?;
            userName = userData['name'] as String?;
            userEmail = FirebaseAuth.instance.currentUser?.email;
          });
        }
      } catch (e) {
        print('⚠️ [SettingsScreen] 사용자 정보 로드 실패: $e');
        // 오류가 발생해도 기본값으로 설정
        if (mounted) {
          setState(() {
            userName = '사용자';
            userEmail = FirebaseAuth.instance.currentUser?.email ?? 'user@example.com';
          });
        }
      }

      // 아이 정보 로드
      try {
        final childDoc = await FirebaseFirestore.instance.collection('children').doc(uid).get();
        final childData = childDoc.data();
        if (childData != null && mounted) {
          setState(() {
            childName = childData['name'] as String?;
            childGender = childData['gender'] as String?;
            final birthDateTimestamp = childData['birthDate'] as Timestamp?;
            if (birthDateTimestamp != null) {
              childBirthDate = birthDateTimestamp.toDate();
            }
            // 나이 계산
            if (childBirthDate != null) {
              final now = DateTime.now();
              int ageMonth = 0;
              if (childBirthDate!.isBefore(now)) {
                ageMonth = ((now.year - childBirthDate!.year) * 12) + 
                           (now.month - childBirthDate!.month);
                if (now.day < childBirthDate!.day) {
                  ageMonth--;
                }
              }
              childFeature = '${ageMonth}개월';
            }
            // 선택된 패키지 로드
            final packageIds = childData['selectedPackages'] as List<dynamic>? ?? [];
            selectedPackages = packageIds.map((id) => _getPackageName(id.toString())).where((name) => name.isNotEmpty).toList();
            
            // activeTags 로드
            final tags = childData['activeTags'] as List<dynamic>? ?? [];
            activeTags = tags.map((tag) => tag.toString()).toList();
            
            // sleepPattern 로드
            sleepPattern = childData['sleepPattern'] as String?;
          });
        } else {
          // children 문서가 없는 경우 기본값 설정
          if (mounted) {
            setState(() {
              childName = null;
              selectedPackages = [];
              activeTags = [];
              sleepPattern = null;
            });
          }
        }
      } catch (e) {
        print('⚠️ [SettingsScreen] 아이 정보 로드 실패: $e');
        // 오류가 발생해도 기본값으로 설정
        if (mounted) {
          setState(() {
            childName = null;
            selectedPackages = [];
            activeTags = [];
            sleepPattern = null;
          });
        }
      }
    } catch (e, stackTrace) {
      print('❌ [SettingsScreen] 데이터 로드 중 예외 발생: $e');
      print('스택 트레이스: $stackTrace');
      // 예외가 발생해도 화면은 표시되도록 함
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      // 나이 계산
      String childAge = '';
      if (childBirthDate != null) {
        try {
          final now = DateTime.now();
          int ageMonth = 0;
          if (childBirthDate!.isBefore(now)) {
            ageMonth = ((now.year - childBirthDate!.year) * 12) + 
                       (now.month - childBirthDate!.month);
            if (now.day < childBirthDate!.day) {
              ageMonth--;
            }
          }
          childAge = '$ageMonth개월';
        } catch (e) {
          print('⚠️ [SettingsScreen] 나이 계산 오류: $e');
          childAge = '';
        }
      }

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
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 사용자 정보 카드
            _buildUserInfoCard(userName ?? '사용자', userEmail ?? 'user@example.com'),
            const SizedBox(height: 16),
            // 부부 연결 카드
            _buildPartnerConnectionCard(),
            const SizedBox(height: 16),
            // 아이 정보 카드
            _buildChildInfoCard(
              childName ?? '로딩 중...',
              childAge.isNotEmpty ? childAge : '로딩 중...',
              childGender ?? '',
              childFeature ?? '로딩 중...',
            ),
            const SizedBox(height: 16),
            // 확장팩 관리 카드
            _buildPackageCard(selectedPackages),
            const SizedBox(height: 16),
            // 포인트/프리미엄 카드
            _buildPointsCard(),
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
    } catch (e, stackTrace) {
      print('❌ [SettingsScreen] build 오류: $e');
      print('스택 트레이스: $stackTrace');
      // 오류 발생 시 기본 화면 표시
      return Scaffold(
        backgroundColor: Palette.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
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
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                '화면을 불러오는 중 오류가 발생했습니다',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 16,
                  color: Palette.greyText,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  setState(() {});
                },
                child: Text('다시 시도'),
              ),
            ],
          ),
        ),
      );
    }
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
              // 로그아웃 확인 다이얼로그
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('로그아웃'),
                  content: const Text('정말 로그아웃 하시겠습니까?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('취소'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                      child: const Text('로그아웃'),
                    ),
                  ],
                ),
              );

              if (shouldLogout == true) {
                try {
                  await _authService.logout();
                  // 로그아웃 후 로그인 화면으로 이동
                  if (mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false, // 모든 이전 라우트 제거
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('로그아웃 중 오류가 발생했습니다: $e'),
                        backgroundColor: Colors.red,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                }
              }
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
                  _showEditChildInfoDialog();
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
            (name.isNotEmpty && age.isNotEmpty)
                ? '$name·$age ${gender.isNotEmpty ? gender : ''}'
                : '아이 정보를 입력해주세요',
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 16,
              color: Palette.black,
            ),
          ),
          if (feature.isNotEmpty && feature != '로딩 중...')
            ...[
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
          // activeTags 표시
          if (activeTags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: activeTags.map((tag) {
                final tagNames = {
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
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Palette.mainRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    tagNames[tag] ?? tag,
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 12,
                      color: Palette.mainRed,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          // sleepPattern 표시
          if (sleepPattern != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.bedtime, size: 16, color: Palette.greyText),
                const SizedBox(width: 4),
                Text(
                  sleepPattern == 'early'
                      ? '일찍 자고 일찍 일어나요'
                      : sleepPattern == 'late'
                          ? '늦게 자고 늦게 일어나요'
                          : '규칙적인 수면 패턴이에요',
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 12,
                    color: Palette.greyText,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showEditChildInfoDialog() {
    final nameController = TextEditingController(text: childName ?? '');
    DateTime? selectedBirthDate = childBirthDate;
    String? selectedGender = childGender;
    List<String> selectedTags = List.from(activeTags);
    String? selectedSleepPattern = sleepPattern;
    bool isSaving = false;

    // 사용 가능한 태그 목록
    final List<String> availableTags = [
      'play', 'outdoor', 'language', 'motor', 'social',
      'cognitive', 'creative', 'music', 'reading', 'sensory',
    ];

    // 태그 한글 이름 매핑
    final Map<String, String> tagNames = {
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
    final Map<String, String> sleepPatternOptions = {
      'early': '일찍 자고 일찍 일어나요',
      'regular': '규칙적인 수면 패턴이에요',
      'late': '늦게 자고 늦게 일어나요',
    };

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('아이 정보 수정'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 아이 이름
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: '아이 이름',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                
                // 생년월일
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedBirthDate ?? DateTime.now().subtract(const Duration(days: 365)),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                      locale: const Locale('ko', 'KR'),
                    );
                    if (picked != null) {
                      setDialogState(() {
                        selectedBirthDate = picked;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today),
                        const SizedBox(width: 16),
                        Flexible(
                          child: Text(
                            selectedBirthDate != null
                                ? DateFormat('yyyy년 MM월 dd일').format(selectedBirthDate!)
                                : '생년월일 선택',
                            style: TextStyle(
                              color: selectedBirthDate != null ? Colors.black : Colors.grey,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // 성별
                DropdownButtonFormField<String>(
                  value: selectedGender,
                  decoration: const InputDecoration(
                    labelText: '성별',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: '남아', child: Text('남아')),
                    DropdownMenuItem(value: '여아', child: Text('여아')),
                  ],
                  onChanged: (value) {
                    setDialogState(() {
                      selectedGender = value;
                    });
                  },
                ),
                const SizedBox(height: 24),
                
                // 관심 태그
                const Text(
                  '아이가 좋아하는 활동 (복수 선택 가능)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: availableTags.map((tag) {
                    final isSelected = selectedTags.contains(tag);
                    return FilterChip(
                      label: Text(tagNames[tag] ?? tag),
                      selected: isSelected,
                      onSelected: (selected) {
                        setDialogState(() {
                          if (selected) {
                            selectedTags.add(tag);
                          } else {
                            selectedTags.remove(tag);
                          }
                        });
                      },
                      selectedColor: Palette.mainRed,
                      checkmarkColor: Colors.white,
                      backgroundColor: Colors.grey[200],
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                
                // 수면 패턴
                const Text(
                  '아이의 수면 패턴',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedSleepPattern,
                  decoration: const InputDecoration(
                    labelText: '수면 패턴',
                    border: OutlineInputBorder(),
                  ),
                  items: sleepPatternOptions.entries.map((entry) {
                    return DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedSleepPattern = value;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.of(context).pop(),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: isSaving ? null : () async {
                if (nameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('아이 이름을 입력해주세요')),
                  );
                  return;
                }
                if (selectedBirthDate == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('생년월일을 선택해주세요')),
                  );
                  return;
                }

                setDialogState(() {
                  isSaving = true;
                });

                try {
                  final uid = FirebaseAuth.instance.currentUser?.uid;
                  if (uid == null) {
                    throw Exception('로그인이 필요합니다');
                  }

                  print('아이 정보 저장 시작: uid=$uid');

                  // 나이 계산
                  final now = DateTime.now();
                  int ageMonth = 0;
                  if (selectedBirthDate!.isBefore(now)) {
                    ageMonth = ((now.year - selectedBirthDate!.year) * 12) + 
                               (now.month - selectedBirthDate!.month);
                    if (now.day < selectedBirthDate!.day) {
                      ageMonth--;
                    }
                  }
                  print('계산된 나이: ${ageMonth}개월');

                  // Firestore 문서 존재 여부 확인
                  final docRef = FirebaseFirestore.instance.collection('children').doc(uid);
                  final docSnapshot = await docRef.get();
                  
                  final updateData = {
                    'name': nameController.text.trim(),
                    'birthDate': Timestamp.fromDate(selectedBirthDate!),
                    'ageMonth': ageMonth,
                    if (selectedGender != null) 'gender': selectedGender,
                    'activeTags': selectedTags,
                    'sleepPattern': selectedSleepPattern ?? 'regular',
                    'updatedAt': FieldValue.serverTimestamp(),
                  };

                  if (docSnapshot.exists) {
                    // 문서가 존재하면 업데이트
                    print('기존 문서 업데이트');
                    await docRef.update(updateData);
                  } else {
                    // 문서가 없으면 생성
                    print('새 문서 생성');
                    await docRef.set({
                      ...updateData,
                      'selectedPackages': [],
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                  }

                  print('아이 정보 저장 완료');

                  if (context.mounted) {
                    Navigator.of(context).pop();
                    _loadUserData(); // 데이터 새로고침
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('아이 정보가 수정되었습니다'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e, stackTrace) {
                  print('아이 정보 저장 실패: $e');
                  print('스택 트레이스: $stackTrace');
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('수정 실패: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } finally {
                  if (context.mounted) {
                    setDialogState(() {
                      isSaving = false;
                    });
                  }
                }
              },
              child: isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }

  /// 패키지 ID를 이름으로 변환
  String _getPackageName(String packageId) {
    const map = {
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
    return map[packageId] ?? '';
  }

  Widget _buildPackageCard(List<String> packageNames) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
                    _loadUserData();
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
          if (packageNames.isNotEmpty)
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '현재 적용팩 (${packageNames.length}개):',
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Palette.black,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: packageNames.map((packageName) {
                    final packageData = PackageData.getPackageDetails()[packageName];
                    final packageIcon = packageData?['icon'] as String? ?? '⏰';
                    // 디버깅: 패키지 데이터 확인
                    if (packageData == null) {
                      print('⚠️ [SettingsScreen] 패키지 데이터를 찾을 수 없음: $packageName');
                      print('   사용 가능한 키: ${PackageData.getPackageDetails().keys.toList()}');
                    }
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Palette.mainRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Palette.mainRed.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 이모지 아이콘을 더 명확하게 표시
                          if (packageIcon.isNotEmpty)
                            Text(
                              packageIcon,
                              style: const TextStyle(
                                fontSize: 18,
                                height: 1.0,
                              ),
                            )
                          else
                            const Icon(
                              Icons.extension,
                              size: 16,
                              color: Palette.mainRed,
                            ),
                          const SizedBox(width: 6),
                          Text(
                            packageName,
                            style: TextStyle(
                              fontFamily: AppFonts.primaryFont,
                              fontSize: 13,
                              color: Palette.mainRed,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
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
                    isLoading ? '로딩 중...' : '보유 포인트: ${points}P',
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
                  // 포인트 히스토리 화면으로 이동
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PointsHistoryScreen(),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.grey[300]!),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  '포인트 히스토리',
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
      },
    );
  }
}
