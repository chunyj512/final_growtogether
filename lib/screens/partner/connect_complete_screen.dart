import 'package:flutter/material.dart';
import '../home/home_page.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';

class ConnectCompleteScreen extends StatefulWidget {
  const ConnectCompleteScreen({super.key});

  @override
  State<ConnectCompleteScreen> createState() => _ConnectCompleteScreenState();
}

class _ConnectCompleteScreenState extends State<ConnectCompleteScreen> {
  @override
  void initState() {
    super.initState();
    // 2초 후 자동으로 홈 화면으로 이동
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomePage()),
          (route) => false, // 모든 이전 화면 제거
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.background,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '연결 완료',
                style: TextStyle(
                  fontSize: 24,
                  color: Palette.mainRed,
                  fontWeight: FontWeight.w800,
                  fontFamily: AppFonts.primaryFont,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: 180,
                child: Image.asset(
                  'assets/images/seedling_placeholder.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Text(
                      '🌱',
                      style: TextStyle(fontSize: 60),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '배우자와 연결되었습니다!',
                style: TextStyle(
                  fontSize: 16,
                  color: Palette.greyText,
                  fontFamily: AppFonts.primaryFont,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '잠시 후 홈 화면으로 이동합니다',
                style: TextStyle(
                  fontSize: 12,
                  color: Palette.greyText.withOpacity(0.7),
                  fontFamily: AppFonts.primaryFont,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
