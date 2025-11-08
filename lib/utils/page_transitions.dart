import 'package:flutter/material.dart';

// 슬라이드 애니메이션 (하단 네비게이션 바 전환용)
class SlidePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  final SlideDirection direction;

  SlidePageRoute({
    required this.page,
    this.direction = SlideDirection.left,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => PopScope(
            canPop: false,
            child: page,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            Offset begin;
            Offset end = Offset.zero;

            switch (direction) {
              case SlideDirection.left:
                begin = const Offset(1.0, 0.0);
                break;
              case SlideDirection.right:
                begin = const Offset(-1.0, 0.0);
                break;
              case SlideDirection.up:
                begin = const Offset(0.0, 1.0);
                break;
              case SlideDirection.down:
                begin = const Offset(0.0, -1.0);
                break;
            }

            var curve = Curves.easeInOut;
            var tween = Tween(begin: begin, end: end).chain(
              CurveTween(curve: curve),
            );

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          fullscreenDialog: false,
        );
}

enum SlideDirection {
  left,
  right,
  up,
  down,
}

// 페이드 애니메이션 (부드럽고 따뜻한 전환)
class FadePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  FadePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => PopScope(
            canPop: false,
            child: page,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              ),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          fullscreenDialog: false,
        );
}

// 스케일 애니메이션 (살짝 확대 후 정착 - 따뜻한 느낌)
class ScalePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  ScalePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => PopScope(
            canPop: false,
            child: page,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return ScaleTransition(
              scale: Tween<double>(
                begin: 0.95,
                end: 1.0,
              ).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOut,
                ),
              ),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 400),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          fullscreenDialog: false,
        );
}

// 하단에서 올라오는 애니메이션 (모달용 - 따뜻한 모달 느낌)
class BottomUpPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  BottomUpPageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => PopScope(
            canPop: false,
            child: page,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final offsetAnimation = Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
            );
            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 350),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          fullscreenDialog: false,
        );
}

// 전환 효과 없음 (몰입 흐름 유지용)
class NoTransitionPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  NoTransitionPageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => PopScope(
            canPop: false,
            child: page,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return child;
          },
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          fullscreenDialog: false,
        );
}

/// 🌿 스와이프 제거 + 페이드 전환만 적용하는 빌더
/// 
/// MaterialApp의 pageTransitionsTheme에서 사용하여
/// 앱 전체에서 슬라이드/스와이프 전환을 완전히 비활성화하고
/// 부드러운 페이드 전환만 적용합니다.
class FadeOnlyTransitionsBuilder extends PageTransitionsBuilder {
  const FadeOnlyTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOut,
      ),
      child: child,
    );
  }
}

/// 🌿 같이키우기 앱 전환 효과 유틸리티
/// 
/// 감정적으로 부드럽고 안정적인 전환을 제공합니다.
/// "휴식", "감정 완화", "인지 부하 감소", "따뜻한 AI" 키워드에 맞춘 전환 스타일입니다.
class AppTransitions {
  /// 페이드 전환 (차분하고 안정적)
  /// 
  /// **추천 사용:**
  /// - 루틴 → 리포트 이동
  /// - 상담 → 메인 복귀
  /// - 팩 선택 팝업
  /// - 하루가 전환되는 느낌
  static Future<T?> fade<T>(BuildContext context, Widget page) {
    return Navigator.push<T>(
      context,
      FadePageRoute(page: page),
    );
  }

  /// 스케일 전환 (살짝 확대 후 정착 - 따뜻한 느낌)
  /// 
  /// **추천 사용:**
  /// - AI 팩 추천 → 팩 상세 보기
  /// - 루틴 세부 가이드 열기
  /// - 새로운 제안 등장 시
  static Future<T?> scale<T>(BuildContext context, Widget page) {
    return Navigator.push<T>(
      context,
      ScalePageRoute(page: page),
    );
  }

  /// 하단에서 올라오는 전환 (따뜻한 모달 느낌)
  /// 
  /// **추천 사용:**
  /// - AI 상담창
  /// - 프리미엄 일기 미리보기
  /// - 개인 공간 진입 시
  static Future<T?> bottomSlide<T>(BuildContext context, Widget page) {
    return Navigator.push<T>(
      context,
      BottomUpPageRoute(page: page),
    );
  }

  /// 전환 효과 없음 (몰입 흐름 유지)
  /// 
  /// **추천 사용:**
  /// - 루틴 체크 완료 후 빠른 이동
  /// - 흐름을 끊지 않아야 할 때
  static Future<T?> none<T>(BuildContext context, Widget page) {
    return Navigator.push<T>(
      context,
      NoTransitionPageRoute(page: page),
    );
  }

  /// 페이드 전환 (pushReplacement)
  static void fadeReplace(BuildContext context, Widget page) {
    Navigator.pushReplacement(
      context,
      FadePageRoute(page: page),
    );
  }

  /// 스케일 전환 (pushReplacement)
  static void scaleReplace(BuildContext context, Widget page) {
    Navigator.pushReplacement(
      context,
      ScalePageRoute(page: page),
    );
  }

  /// 하단에서 올라오는 전환 (pushReplacement)
  static void bottomSlideReplace(BuildContext context, Widget page) {
    Navigator.pushReplacement(
      context,
      BottomUpPageRoute(page: page),
    );
  }

  /// 전환 효과 없음 (pushReplacement)
  static void noneReplace(BuildContext context, Widget page) {
    Navigator.pushReplacement(
      context,
      NoTransitionPageRoute(page: page),
    );
  }
}

/// 🌿 같이키우기 앱 네비게이션 유틸리티
/// 
/// 일관된 네비게이션 관리를 위한 통합 클래스입니다.
/// 기본적으로 페이드 전환을 사용하며, 필요시 다른 전환 효과를 선택할 수 있습니다.
class AppNavigator {
  /// 기본 페이드 전환으로 화면 이동
  /// 
  /// 앱 전체의 기본 전환 효과입니다.
  /// 스와이프 제스처는 비활성화되어 있으며, 부드러운 페이드 전환만 적용됩니다.
  static Future<T?> to<T>(BuildContext context, Widget page) {
    return AppTransitions.fade<T>(context, page);
  }

  /// 스케일 전환으로 화면 이동
  /// 
  /// 새로운 정보나 제안이 등장할 때 사용합니다.
  static Future<T?> toWithScale<T>(BuildContext context, Widget page) {
    return AppTransitions.scale<T>(context, page);
  }

  /// 하단에서 올라오는 전환으로 화면 이동
  /// 
  /// 모달 느낌의 화면(상담, 일기 미리보기 등)에 사용합니다.
  static Future<T?> toWithBottomSlide<T>(BuildContext context, Widget page) {
    return AppTransitions.bottomSlide<T>(context, page);
  }

  /// 전환 효과 없이 화면 이동
  /// 
  /// 빠른 화면 전환이 필요할 때 사용합니다 (루틴 체크 완료 등).
  static Future<T?> toWithoutTransition<T>(BuildContext context, Widget page) {
    return AppTransitions.none<T>(context, page);
  }

  /// 기본 페이드 전환으로 화면 교체 (pushReplacement)
  static void replaceWith(BuildContext context, Widget page) {
    AppTransitions.fadeReplace(context, page);
  }

  /// 스케일 전환으로 화면 교체 (pushReplacement)
  static void replaceWithScale(BuildContext context, Widget page) {
    AppTransitions.scaleReplace(context, page);
  }

  /// 하단에서 올라오는 전환으로 화면 교체 (pushReplacement)
  static void replaceWithBottomSlide(BuildContext context, Widget page) {
    AppTransitions.bottomSlideReplace(context, page);
  }

  /// 전환 효과 없이 화면 교체 (pushReplacement)
  static void replaceWithoutTransition(BuildContext context, Widget page) {
    AppTransitions.noneReplace(context, page);
  }

  /// 뒤로가기
  static void back<T>(BuildContext context, [T? result]) {
    Navigator.pop<T>(context, result);
  }

  /// 모든 화면을 닫고 특정 화면으로 이동
  static void toAndRemoveUntil(BuildContext context, Widget page) {
    Navigator.pushAndRemoveUntil(
      context,
      FadePageRoute(page: page),
      (route) => false,
    );
  }
}

