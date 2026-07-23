import 'dart:async';
import 'dart:math' show cos, pi, sin;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
// ── Themes & Blocs ──
import 'package:grammar_qa_app/core/theme/app_theme.dart';
import 'package:grammar_qa_app/core/theme/bloc/theme_bloc.dart';
import 'package:grammar_qa_app/core/utils/app_logger.dart';
import 'package:grammar_qa_app/features/admin/presentation/screens/admin_dashboard.dart';
import 'package:grammar_qa_app/features/ads/bloc/ad_cubit.dart';
import 'package:grammar_qa_app/features/ai_tutor/presentation/screens/ai_tutor_screen.dart';
import 'package:grammar_qa_app/features/ai_tutor/presentation/screens/main_sections_page.dart';
import 'package:grammar_qa_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grammar_qa_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:grammar_qa_app/features/auth/presentation/screens/login_screen.dart';
import 'package:grammar_qa_app/features/auth/presentation/screens/register_screen.dart';
import 'package:grammar_qa_app/features/certificates/presentation/screens/certificate_screen.dart';
import 'package:grammar_qa_app/features/home/presentation/screens/home_screen.dart';
import 'package:grammar_qa_app/features/leaderboard/presentation/screens/leaderboard_screen.dart';
import 'package:grammar_qa_app/features/lessons/domain/entities/lesson_entity.dart';
import 'package:grammar_qa_app/features/lessons/presentation/screens/lesson_detail_screen.dart';
import 'package:grammar_qa_app/features/lessons/presentation/screens/lessons_screen.dart';
import 'package:grammar_qa_app/features/live_sessions/presentation/screens/live_sessions_screen.dart';
import 'package:grammar_qa_app/features/progress/presentation/screens/progress_screen.dart';
import 'package:grammar_qa_app/features/quiz/presentation/screens/quiz_screen.dart';
import 'package:grammar_qa_app/features/quiz/presentation/screens/result_screen.dart';
// ── Screens ──
import 'package:grammar_qa_app/features/splash/presentation/screens/splash_screen.dart';
import 'package:grammar_qa_app/features/teacher/presentation/screens/teacher_portal_screen.dart';
import 'package:grammar_qa_app/injection.dart';

/// ═══════════════════════════════════════════════════════════════
/// 🗺️ Safe App Router
/// ═══════════════════════════════════════════════════════════════
class AppRouter {
  static Route<dynamic>? generateRoute(RouteSettings settings) {
    AppLogger.d('Navigating to route: ${settings.name}');

    switch (settings.name) {
      case '/':
        return MaterialPageRoute(
          builder: (ctx) => SplashScreen(
            onComplete: () {
              Navigator.of(ctx).pushReplacementNamed('/login');
            },
          ),
        );
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/register':
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case '/forgot-password':
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case '/home':
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case '/admin':
        return MaterialPageRoute(builder: (_) => const AdminDashboard());
      case '/live-sessions':
        return MaterialPageRoute(builder: (_) => const LiveSessionScreen());
      case '/leaderboard':
        return MaterialPageRoute(builder: (_) => const LeaderboardScreen());
      case '/ai-tutor':
        return MaterialPageRoute(builder: (_) => const MainSectionsPage());
      case '/ai-chat':
        return MaterialPageRoute(builder: (_) => const AiTutorScreen());
      case '/teacher-portal':
        return MaterialPageRoute(builder: (_) => const TeacherPortalScreen());
      case '/lessons':
        return MaterialPageRoute(builder: (_) => const LessonsScreen());
      case '/progress':
        return MaterialPageRoute(builder: (_) => const ProgressScreen());

      // ── حماية التوجيه بالوسائط المستلمة (Arguments Validation) ──
      case '/certificate':
        final args = settings.arguments;
        if (args is Map<String, dynamic>) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => CertificateScreen(
              userName: args['userName']?.toString() ?? '',
              level: args['level']?.toString() ?? '',
              percentage: (args['percentage'] as num?)?.toDouble() ?? 0.0,
              completionDate: args['completionDate'] is DateTime ? args['completionDate'] as DateTime : DateTime.now(),
            ),
          );
        }
        return _errorRoute('Certificate data missing or corrupted');

      case '/quiz':
        final args = settings.arguments;
        if (args is Map<String, dynamic>) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => QuizScreen(
              level: args['level']?.toString() ?? '0',
              grade: (args['grade'] as num?)?.toInt() ?? 0,
            ),
          );
        }
        return _errorRoute('Quiz configuration arguments missing');

      case '/result':
        final args = settings.arguments;
        if (args is Map<String, dynamic>) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => ResultScreen(
              score: (args['score'] as num?)?.toInt() ?? 0,
              totalQuestions: (args['totalQuestions'] as num?)?.toInt() ?? 0,
              userAnswers:
                  args['userAnswers'] is List ? (args['userAnswers'] as List).cast<Map<String, dynamic>>() : [],
              category: args['category']?.toString() ?? '',
              level: args['level']?.toString() ?? '',
            ),
          );
        }
        return _errorRoute('Result screen arguments missing');

      case '/lesson-detail':
        final args = settings.arguments;
        if (args is Map<String, dynamic> && args['lesson'] is LessonEntity) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => LessonDetailScreen(
              lesson: args['lesson'] as LessonEntity,
              levelColor: args['levelColor'] is Color ? args['levelColor'] as Color : Colors.blue,
            ),
          );
        }
        return _errorRoute('Lesson entity or decoration color missing');

      default:
        AppLogger.w('Attempted navigation to unknown route: ${settings.name}');
        return _errorRoute('Page not found');
    }
  }

  static Route<dynamic> _errorRoute(String message) {
    AppLogger.e('Routing Exception: $message');
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '❌ خطأ في تحميل الصفحة: $message',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
            ),
          ),
        ),
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════
/// 🎨 ARABIC PATTERN PAINTER (Islamic Geometric Background)
/// ═══════════════════════════════════════════════════════════════
class ArabicPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD4AF37).withAlpha((0.06 * 255).toInt())
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = const Color(0xFFD4AF37).withAlpha((0.02 * 255).toInt())
      ..style = PaintingStyle.fill;

    const spacing = 55.0;

    for (var x = -spacing; x < size.width + spacing; x += spacing) {
      for (var y = -spacing; y < size.height + spacing; y += spacing) {
        _drawIslamicStar(canvas, Offset(x, y), 22, paint, fillPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;

  void _drawIslamicStar(Canvas canvas, Offset center, double radius, Paint paint, Paint fillPaint) {
    final path = Path();
    const points = 8;

    for (var i = 0; i < points * 2; i++) {
      final angle = (i * 22.5 - 90) * pi / 180;
      final r = i % 2 == 0 ? radius : radius * 0.38;
      final x = center.dx + r * cos(angle);
      final y = center.dy + r * sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, paint);
    canvas.drawCircle(center, radius * 0.12, paint);

    final crossPaint = Paint()
      ..color = const Color(0xFFD4AF37).withAlpha((0.04 * 255).toInt())
      ..strokeWidth = 0.8;

    canvas.drawLine(
      Offset(center.dx - radius * 0.6, center.dy),
      Offset(center.dx + radius * 0.6, center.dy),
      crossPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius * 0.6),
      Offset(center.dx, center.dy + radius * 0.6),
      crossPaint,
    );
  }
}

/// ═══════════════════════════════════════════════════════════════
/// 🕋 GrammarQAApp ROOT
/// ═══════════════════════════════════════════════════════════════
class GrammarQAApp extends StatelessWidget {
  const GrammarQAApp({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => getIt<ThemeBloc>()..add(const LoadTheme())),
          BlocProvider(create: (_) => getIt<AuthBloc>()),
          BlocProvider(
            create: (_) {
              final adCubit = getIt<AdCubit>();
              unawaited(adCubit.initialize());
              AppLogger.i('AdCubit initialized via Root Application Layer');
              return adCubit;
            },
          ),
        ],
        child: BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, state) => MaterialApp(
            title: 'أستاذ النحو العربي',
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar', 'EG'),
            supportedLocales: const [Locale('ar', 'EG'), Locale('en', 'US')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) => Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: CustomPaint(
                  painter: ArabicPatternPainter(),
                  child: child,
                ),
              ),
            ),
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: state.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            initialRoute: '/',
            onGenerateRoute: AppRouter.generateRoute,
          ),
        ),
      );
}
