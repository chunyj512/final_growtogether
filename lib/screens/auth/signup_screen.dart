import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController childNameController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _obscurePassword = true;
  bool _isLoading = false;
  DateTime? _childBirthDate;
  DateTime? _dday;
  String? _childGender;

  final Color mainColor = const Color(0xFFD26A5C);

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
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),

              const SizedBox(height: 30),

              Text(
                '계정을 만들고\n같이 키워봐요!',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: mainColor,
                ),
              ),

              const SizedBox(height: 50),

              // 이름 입력
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F9F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    icon: Icon(Icons.person_outline, color: Colors.black),
                    hintText: '이름을 입력해주세요',
                    border: InputBorder.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 이메일 입력
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F9F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    icon: Icon(Icons.email_outlined, color: Colors.black),
                    hintText: '이메일을 입력해주세요',
                    border: InputBorder.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 비밀번호 입력
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F9F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    icon: const Icon(Icons.lock_outline, color: Colors.black),
                    hintText: '비밀번호를 입력해주세요',
                    border: InputBorder.none,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off : Icons.visibility,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
              
              // 구분선
              Divider(color: Colors.grey[300]),
              
              const SizedBox(height: 30),
              
              Text(
                '아이 정보',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: mainColor,
                ),
              ),
              
              const SizedBox(height: 20),

              // 아이 이름 입력
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F9F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: childNameController,
                  decoration: const InputDecoration(
                    icon: Icon(Icons.child_care, color: Colors.black),
                    hintText: '아이 이름을 입력해주세요',
                    border: InputBorder.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 아이 생년월일 선택
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().subtract(const Duration(days: 365)),
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                    locale: const Locale('ko', 'KR'),
                  );
                  if (picked != null) {
                    setState(() {
                      _childBirthDate = picked;
                    });
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9F9F9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.black),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          _childBirthDate != null
                              ? DateFormat('yyyy년 MM월 dd일').format(_childBirthDate!)
                              : '아이 생년월일을 선택해주세요',
                          style: TextStyle(
                            color: _childBirthDate != null ? Colors.black : Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 아이 성별 선택
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F9F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Icon(Icons.person, color: Colors.black),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButton<String>(
                        value: _childGender,
                        isExpanded: true,
                        underline: const SizedBox(),
                        hint: const Text('아이 성별을 선택해주세요', style: TextStyle(color: Colors.grey)),
                        items: const [
                          DropdownMenuItem(value: '남아', child: Text('남아')),
                          DropdownMenuItem(value: '여아', child: Text('여아')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _childGender = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
              
              // 구분선
              Divider(color: Colors.grey[300]),
              
              const SizedBox(height: 30),
              
              Text(
                '출산 예정일 (선택사항)',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: mainColor,
                ),
              ),
              
              const SizedBox(height: 10),
              
              Text(
                '임신 중이시라면 출산 예정일을 입력해주세요',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              
              const SizedBox(height: 20),

              // 출산 예정일 선택
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 90)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    locale: const Locale('ko', 'KR'),
                  );
                  if (picked != null) {
                    setState(() {
                      _dday = picked;
                    });
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9F9F9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Row(
                    children: [
                      const Icon(Icons.event, color: Colors.black),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          _dday != null
                              ? DateFormat('yyyy년 MM월 dd일').format(_dday!)
                              : '출산 예정일을 선택해주세요 (선택사항)',
                          style: TextStyle(
                            color: _dday != null ? Colors.black : Colors.grey,
                          ),
                        ),
                      ),
                      if (_dday != null)
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () {
                            setState(() {
                              _dday = null;
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 50),

              // 계정 만들기 버튼
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSignUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mainColor,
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
                      : const Text(
                          '계정 만들기',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 20),

              // 이미 계정이 있나요? 로그인하기
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    '이미 계정이 있으신가요? ',
                    style: TextStyle(color: Colors.grey),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Text(
                      '로그인하기',
                      style: TextStyle(
                        color: mainColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSignUp() async {
    // 입력 검증
    if (nameController.text.trim().isEmpty) {
      _showError('이름을 입력해주세요.');
      return;
    }
    if (emailController.text.trim().isEmpty) {
      _showError('이메일을 입력해주세요.');
      return;
    }
    if (passwordController.text.isEmpty) {
      _showError('비밀번호를 입력해주세요.');
      return;
    }
    if (passwordController.text.length < 6) {
      _showError('비밀번호는 최소 6자 이상이어야 합니다.');
      return;
    }
    if (childNameController.text.trim().isEmpty) {
      _showError('아이 이름을 입력해주세요.');
      return;
    }
    if (_childBirthDate == null) {
      _showError('아이 생년월일을 선택해주세요.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      print('회원가입 시작: ${emailController.text.trim()}');
      final error = await _authService.signUp(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        dday: _dday,
        childName: childNameController.text.trim(),
        childBirthDate: _childBirthDate!,
        childGender: _childGender,
      );

      if (!mounted) return;

      if (error != null) {
        print('회원가입 에러: $error');
        _showError(error);
      } else {
        print('회원가입 성공');
        // 회원가입 성공 - AuthGate가 자동으로 HomePage로 이동시킴
        // 잠시 대기 후 화면 닫기 (AuthGate가 인증 상태 변경을 감지할 시간 확보)
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          Navigator.of(context).pop();
        }
      }
    } catch (e, stackTrace) {
      print('회원가입 예외 발생: $e');
      print('스택 트레이스: $stackTrace');
      if (!mounted) return;
      _showError('알 수 없는 오류가 발생했습니다: $e');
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

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    childNameController.dispose();
    super.dispose();
  }
}
