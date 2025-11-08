import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../screens/home/home_page.dart';
import '../screens/auth/start_screen.dart';
import '../screens/auth/child_info_setup_screen.dart';
import '../providers/partner_provider.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          // 로그인된 경우 아이 정보 확인
          return _ChildInfoChecker(user: snapshot.data!);
        }
        return const StartScreen();
      },
    );
  }
}

/// 아이 정보가 있는지 확인하고 없으면 입력 화면으로 이동
class _ChildInfoChecker extends StatefulWidget {
  final User user;
  
  const _ChildInfoChecker({required this.user});

  @override
  State<_ChildInfoChecker> createState() => _ChildInfoCheckerState();
}

class _ChildInfoCheckerState extends State<_ChildInfoChecker> {
  bool _isChecking = true;
  bool _needsSetup = false;

  @override
  void initState() {
    super.initState();
    // PartnerProvider 먼저 초기화 (동기적으로)
    final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
    partnerProvider.loadPartnerInfo();
    _checkChildInfo();
  }

  Future<void> _checkChildInfo() async {
    try {
      // PartnerProvider에서 sharedChildId 확인
      final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
      await partnerProvider.loadPartnerInfo();
      
      // 연동되어 있으면 sharedChildId 사용, 없으면 user.uid 사용
      final childId = partnerProvider.sharedChildId ?? widget.user.uid;
      
      final childDoc = await FirebaseFirestore.instance
          .collection('children')
          .doc(childId)
          .get();

      if (!childDoc.exists) {
        // children 문서가 없으면 생성 필요
        setState(() {
          _needsSetup = true;
          _isChecking = false;
        });
        return;
      }

      final data = childDoc.data();
      final hasActiveTags = data?['activeTags'] != null;
      final hasSleepPattern = data?['sleepPattern'] != null;

      // activeTags나 sleepPattern이 없으면 입력 화면으로
      if (!hasActiveTags || !hasSleepPattern) {
        setState(() {
          _needsSetup = true;
          _isChecking = false;
        });
      } else {
        setState(() {
          _needsSetup = false;
          _isChecking = false;
        });
      }
    } catch (e) {
      print('❌ [AuthGate] 아이 정보 확인 실패: $e');
      // 에러 발생 시 홈으로 이동
      setState(() {
        _needsSetup = false;
        _isChecking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_needsSetup) {
      return const ChildInfoSetupScreen();
    }

    return const HomePage();
  }
}