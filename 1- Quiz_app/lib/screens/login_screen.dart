import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../core/patterns/singleton/user_session.dart';
import '../core/providers/quiz_provider.dart';
import '../main.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  String _errorMessage = '';
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  void _submit() async {
    final username = _nameController.text.trim();
    final password = _passController.text.trim();

    if (username.isNotEmpty && password.isNotEmpty) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      final provider = Provider.of<QuizProvider>(context, listen: false);

      try {
        final user = provider.users.firstWhere(
          (u) => u['username'] == username && u['password'] == password,
        );

        final session = UserSession();
        session.userName = user['username'];
        session.role = user['role'];
        session.grade = user['grade'];
        session.totalScore = user['totalScore'] ?? 0;
        session.quizzesPassed = user['quizzesPassed'] ?? 0;

        if (!mounted) return;

        if (session.role == 'admin') {
          Navigator.pushReplacementNamed(context, '/admin_dashboard');
        } else {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _errorMessage = 'Incorrect username or password';
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _errorMessage = 'Please fill in all fields';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D1B2A), Color(0xFF1B2838)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: size.width * 0.08,
              vertical: 40,
            ),
            child: Column(
              children: [
                SizedBox(height: size.height * 0.06),

                // Logo
                FadeInDown(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0x3300897B),
                      border: Border.all(
                        color: const Color(0x6600897B),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.psychology_rounded,
                      size: 50,
                      color: ZekaLiteApp.kAccent,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Title
                FadeInDown(
                  delay: const Duration(milliseconds: 200),
                  child: const Text(
                    'Zeka Lite',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: ZekaLiteApp.kAccent,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                FadeInDown(
                  delay: const Duration(milliseconds: 300),
                  child: const Text(
                    'Sign in to continue',
                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0x9980CBC4),
                    ),
                  ),
                ),

                SizedBox(height: size.height * 0.05),

                // Login Card
                FadeInUp(
                  delay: const Duration(milliseconds: 400),
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: ZekaLiteApp.kSurfaceLight,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: const Color(0x2600897B),
                      ),
                    ),
                    child: Column(
                      children: [
                        // Username
                        TextField(
                          controller: _nameController,
                          style: const TextStyle(color: ZekaLiteApp.kTextPrimary),
                          decoration: const InputDecoration(
                            labelText: 'Username',
                            prefixIcon: Icon(
                              Icons.person_outline_rounded,
                              color: Color(0xB300897B),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Password
                        TextField(
                          controller: _passController,
                          obscureText: !_isPasswordVisible,
                          style: const TextStyle(color: ZekaLiteApp.kTextPrimary),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(
                              Icons.lock_outline_rounded,
                              color: Color(0xB300897B),
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isPasswordVisible
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded,
                                color: ZekaLiteApp.kTextSecondary,
                              ),
                              onPressed: () => setState(
                                () => _isPasswordVisible = !_isPasswordVisible,
                              ),
                            ),
                          ),
                        ),

                        // Error message
                        if (_errorMessage.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0x26EF5350),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0x4DEF5350),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: ZekaLiteApp.kError,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _errorMessage,
                                      style: const TextStyle(
                                        color: ZekaLiteApp.kError,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        const SizedBox(height: 28),

                        // Login Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submit,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Login',
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
