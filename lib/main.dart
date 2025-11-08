// lib/main.dart
import 'dart:ui' as ui; // 전역 에러 핸들러용

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // kIsWeb
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Providers
import 'providers/user_provider.dart';
import 'providers/partner_provider.dart';
import 'providers/todo_provider.dart';
import 'providers/calendar_provider.dart';
import 'providers/points_provider.dart';

// Screens
import 'screens/home/home_page.dart';
import 'screens/todo/todo_page.dart';
import 'screens/todo/todo_ai_page.dart';
import 'screens/counselor/counselor_selection_page.dart';
import 'screens/calendar/calendar_screen.dart';
import 'screens/partner/connect_partner_screen.dart';
import 'screens/partner/connect_complete_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/start_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/child_info_setup_screen.dart';
import 'screens/settings/settings_screen.dart';

// Widgets
import 'widgets/auth_gate.dart';

// Utils
import 'utils/page_transitions.dart';

// Firebase / Auth
import 'firebase_options.dart';

/// 🔧 빌드 타임 환경값(비밀 아님): 웹/네이티브 공통 API 베이스
/// flutter build 시 --dart-define=API_BASE=/api 로 주입(미주입 시 기본값 /api)
const apiBase = String.fromEnvironment('API_BASE', defaultValue: '/api');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔥 전역 에러 핸들러 (릴리스 빌드에서 원인 추적용)
  FlutterError.onError = (FlutterErrorDetails details) {
    try {
      FlutterError.dumpErrorToConsole(details);
    } catch (e) {
      // 웹 환경에서 dumpErrorToConsole이 실패할 수 있으므로 안전하게 처리
      // ignore: avoid_print
      print('🔥 Flutter Error: ${details.exception}\n${details.stack}');
    }
  };
  ui.PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    // ignore: avoid_print
    print('🔥 Uncaught: $error\n$stack');
    return true;
  };

  // 1) Firebase 초기화 (web 포함)
  try {
    print('Firebase 초기화 시작...');
    print('현재 플랫폼: ${kIsWeb ? "웹" : "네이티브"}');
    final options = DefaultFirebaseOptions.currentPlatform;
    print('Firebase 옵션: ${options.projectId}');
    await Firebase.initializeApp(
      options: options,
    );
    print('Firebase 초기화 성공');
    
    // Firebase Auth 사용 가능 여부 확인
    try {
      final auth = FirebaseAuth.instance;
      print('Firebase Auth 인스턴스 생성 성공');
      print('현재 사용자: ${auth.currentUser?.email ?? "없음"}');
    } catch (e) {
      print('⚠️ Firebase Auth 사용 불가: $e');
    }
  } catch (e, stackTrace) {
    print('🔥 Firebase 초기화 실패: $e');
    print('스택 트레이스: $stackTrace');
    rethrow;
  }

  // 2) Intl (ko_KR 로케일)
  await initializeDateFormatting('ko_KR', null);

  // 3) .env는 "웹이 아닐 때만" 로드 (네이티브 로컬 개발용)
  if (!kIsWeb) {
    try {
      await dotenv.load(fileName: ".env");
      // 필요 시 네이티브에서 dotenv로 불러온 키를 사용 (웹에서는 절대 사용 금지)
      // final openaiKey = dotenv.env['OPENAI_API_KEY'];
      // if (openaiKey != null && openaiKey.isNotEmpty) { ... }
    } catch (_) {
      // 개발 편의를 위한 무시 (크래시 금지)
    }
  }

  // 4) 빌드 타임 주입값 확인(브라우저 Console에 찍힘)
  // ignore: avoid_print
  print('API_BASE = $apiBase');

  runApp(const AppRoot());
}

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => PartnerProvider()),
        ChangeNotifierProvider(create: (_) => TodoProvider()),
        ChangeNotifierProvider(create: (_) => CalendarProvider()),
        ChangeNotifierProvider(create: (_) => PointsProvider()),
        // ⚠️ EmotionProvider 제거됨 (감정 기능 제외)
      ],
      child: const MyApp(),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Grow Together',
      // 로케일 설정
      locale: const Locale('ko', 'KR'),
      supportedLocales: const [
        Locale('ko', 'KR'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // ✅ 스와이프 제거 + 부드러운 페이드 전환만 적용
      theme: ThemeData(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeOnlyTransitionsBuilder(),
            TargetPlatform.iOS: FadeOnlyTransitionsBuilder(),
            TargetPlatform.macOS: FadeOnlyTransitionsBuilder(),
            TargetPlatform.windows: FadeOnlyTransitionsBuilder(),
            TargetPlatform.linux: FadeOnlyTransitionsBuilder(),
          },
        ),
      ),
      // 인증 상태에 따라 자동으로 화면 전환
      home: const AuthGate(),
      // 개발 모드로 직접 HomePage로 가려면 아래 주석 해제
      // home: const HomePage(),
      // 모든 라우트를 합집합으로 등록
      routes: {
        '/start': (context) => const StartScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/child-info-setup': (context) => const ChildInfoSetupScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/link-partner': (context) => const ConnectPartnerScreen(),
        '/connect-complete': (context) => const ConnectCompleteScreen(),
        '/home': (context) => const HomePage(),
        '/todo': (context) => const TodoPage(),
        '/todo-ai': (context) => const TodoAiPage(),
        '/chat': (context) => const CounselorSelectionPage(),
        '/calendar': (context) => const CalendarScreen(),
      },
    );
  }
}
