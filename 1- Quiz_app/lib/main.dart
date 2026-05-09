import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/patterns/observer/timer_observer.dart';
import 'core/providers/quiz_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/quiz_setup_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/results_screen.dart';
import 'screens/review_answers_screen.dart';
import 'screens/management/manage_categories_screen.dart';
import 'screens/management/manage_questions_screen.dart';

import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/manage_users_screen.dart';
import 'screens/admin/manage_grades_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => QuizTimer()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
      ],
      child: const ZekaLiteApp(),
    ),
  );
}

class ZekaLiteApp extends StatelessWidget {
  const ZekaLiteApp({Key? key}) : super(key: key);

  static const Color kPrimary = Color(0xFF00897B);
  static const Color kPrimaryDark = Color(0xFF00695C);
  static const Color kAccent = Color(0xFF00BCD4);
  static const Color kSurface = Color(0xFF0D1B2A);
  static const Color kSurfaceLight = Color(0xFF1B2838);
  static const Color kCardBg = Color(0xFF162230);
  static const Color kSuccess = Color(0xFF66BB6A);
  static const Color kError = Color(0xFFEF5350);
  static const Color kWarning = Color(0xFFFFA726);
  static const Color kTextPrimary = Color(0xFFE0F2F1);
  static const Color kTextSecondary = Color(0xFF80CBC4);

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = ThemeData.dark().textTheme;
    TextTheme cairoTextTheme;
    try {
      cairoTextTheme = GoogleFonts.cairoTextTheme(baseTextTheme);
    } catch (_) {
      cairoTextTheme = baseTextTheme;
    }

    return MaterialApp(
      title: 'Zeka Lite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: kPrimary,
        scaffoldBackgroundColor: kSurface,
        colorScheme: const ColorScheme.dark(
          primary: kPrimary,
          secondary: kAccent,
          surface: kSurface,
          error: kError,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: kTextPrimary,
        ),
        textTheme: cairoTextTheme,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        cardTheme: CardThemeData(
          color: kCardBg,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kSurfaceLight,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0x4D00897B)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kAccent, width: 2),
          ),
          labelStyle: const TextStyle(color: kTextSecondary),
          hintStyle: const TextStyle(color: Color(0x8080CBC4)),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: kPrimary,
          foregroundColor: Colors.white,
          elevation: 8,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: kSurfaceLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', 'AE'),
        Locale('en', 'US'),
      ],
      locale: const Locale('ar', 'AE'),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/setup': (context) => const QuizSetupScreen(),
        '/quiz': (context) => const QuizScreen(),
        '/results': (context) => const ResultsScreen(),
        '/review': (context) => const ReviewAnswersScreen(),
        '/admin_dashboard': (context) => const AdminDashboardScreen(),
        '/manage_categories': (context) => const ManageCategoriesScreen(),
        '/manage_questions': (context) => const ManageQuestionsScreen(),
        '/manage_users': (context) => const ManageUsersScreen(),
        '/manage_grades': (context) => const ManageGradesScreen(),
      },
    );
  }
}
