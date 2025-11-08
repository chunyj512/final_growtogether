import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/palette.dart';
import '../theme/fonts.dart';

/// 포인트 적립 애니메이션 위젯
class PointsEarnedAnimation extends StatefulWidget {
  final int points;
  final int totalPoints;
  final VoidCallback? onComplete;

  const PointsEarnedAnimation({
    super.key,
    required this.points,
    required this.totalPoints,
    this.onComplete,
  });

  @override
  State<PointsEarnedAnimation> createState() => _PointsEarnedAnimationState();

  /// 오버레이로 표시하는 정적 메서드
  static void show(
    BuildContext context, {
    required int points,
    required int totalPoints,
    VoidCallback? onComplete,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;
    
    overlayEntry = OverlayEntry(
      builder: (context) => PointsEarnedAnimation(
        points: points,
        totalPoints: totalPoints,
        onComplete: () {
          overlayEntry.remove();
          onComplete?.call();
        },
      ),
    );

    overlay.insert(overlayEntry);

    // 2초 후 자동으로 제거
    Future.delayed(const Duration(seconds: 2), () {
      if (overlayEntry.mounted) {
        overlayEntry.remove();
        onComplete?.call();
      }
    });
  }
}

class _PointsEarnedAnimationState extends State<PointsEarnedAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(0, -0.3),
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Material(
        color: Colors.transparent,
        child: Center(
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 별 아이콘 애니메이션
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.elasticOut,
                        builder: (context, value, child) {
                          return Transform.rotate(
                            angle: value * 2 * math.pi,
                            child: Transform.scale(
                              scale: 0.5 + (value * 0.5),
                              child: Icon(
                                Icons.stars,
                                size: 64,
                                color: Palette.mainRed,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      // 포인트 텍스트
                      Text(
                        '+${widget.points}P',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Palette.mainRed,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // 총 포인트 텍스트
                      Text(
                        '총 ${widget.totalPoints}P',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 16,
                          color: Palette.greyText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

