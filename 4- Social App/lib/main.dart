import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'core/router.dart';
import 'core/theme.dart';
import 'patterns/singleton/session_manager.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';

const String supabaseUrl = 'https://cdkpgfdxsisbsnxybreu.supabase.co';
const String supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNka3BnZmR4c2lzYnNueHlicmV1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc5MTQxNDgsImV4cCI6MjA5MzQ5MDE0OH0.TTYsCSqMBdoBciUlIZY5ccJH8UdoJsOrR6OjTNlss-8';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  timeago.setLocaleMessages('ar', timeago.ArMessages());

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  SessionManager.instance.initialize();

  runApp(const AtheerApp());
}

class AtheerApp extends StatefulWidget {
  const AtheerApp({super.key});

  @override
  State<AtheerApp> createState() => _AtheerAppState();
}

class _AtheerAppState extends State<AtheerApp> {
  late final AuthProvider _authProvider;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider();
    // بناء الـ Router مع ربطه بـ AuthProvider ليُعيد التوجيه عند تغيير الحالة
    _router = AppRouter.createRouter(_authProvider);
    // تهيئة الجلسة
    _authProvider.initialize();
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: MaterialApp.router(
        title: 'شات لايت',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: _router,
      ),
    );
  }
}
