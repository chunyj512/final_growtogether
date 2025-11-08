import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../providers/partner_provider.dart';
import 'connect_complete_screen.dart';

class ConnectPartnerScreen extends StatefulWidget {
  const ConnectPartnerScreen({super.key});

  @override
  State<ConnectPartnerScreen> createState() => _ConnectPartnerScreenState();
}

class _ConnectPartnerScreenState extends State<ConnectPartnerScreen> {
  final TextEditingController _inviteCodeController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              const Text(
                '상대 배우자의\n초대코드를 입력하세요',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  color: Color(0xFFD26A5C),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Color(0xFFF7F7F7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.vpn_key_outlined, color: Colors.grey),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _inviteCodeController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: '초대코드 입력 (예: ABC123)',
                          hintStyle: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFD26A5C),
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  disabledBackgroundColor: Colors.grey,
                ),
                onPressed: _isLoading ? null : _handleConnect,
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
                        '확인하기',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade300,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _isLoading ? null : () {
                  Navigator.pop(context);
                },
                child: const Text(
                  '뒤로가기',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleConnect() async {
    final inviteCode = _inviteCodeController.text.trim().toUpperCase();
    
    if (inviteCode.isEmpty) {
      _showError('초대코드를 입력해주세요.');
      return;
    }

    if (inviteCode.length != 6) {
      _showError('초대코드는 6자리입니다.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final error = await _authService.linkSpouseByInviteCode(inviteCode);

      if (!mounted) return;

      if (error != null) {
        // 마이그레이션 경고는 성공으로 처리하되 경고 표시
        if (error.contains('연동은 완료되었지만')) {
          // 연결 성공 - PartnerProvider 업데이트 (여러 번 시도)
          final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
          await partnerProvider.loadPartnerInfo();
          
          // Firestore 업데이트가 완전히 반영될 때까지 잠시 대기
          await Future.delayed(const Duration(milliseconds: 500));
          await partnerProvider.loadPartnerInfo();
          
          // 경고 메시지와 함께 완료 화면으로 이동
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(error),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 5),
              ),
            );
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const ConnectCompleteScreen()),
            );
          }
        } else {
          _showError(error);
        }
      } else {
        // 연결 성공 - PartnerProvider 업데이트 (여러 번 시도)
        final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
        await partnerProvider.loadPartnerInfo();
        
        // Firestore 업데이트가 완전히 반영될 때까지 잠시 대기
        await Future.delayed(const Duration(milliseconds: 500));
        await partnerProvider.loadPartnerInfo();
        
        // 완료 화면으로 이동
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ConnectCompleteScreen()),
        );
      }
    } catch (e) {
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
    _inviteCodeController.dispose();
    super.dispose();
  }
}
