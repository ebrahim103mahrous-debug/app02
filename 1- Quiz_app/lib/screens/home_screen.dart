import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../core/patterns/singleton/user_session.dart';
import '../core/providers/quiz_provider.dart';
import '../main.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'code': return Icons.terminal_rounded;
      case 'calculate': return Icons.functions_rounded;
      case 'public': return Icons.language_rounded;
      case 'account_balance': return Icons.account_balance_rounded;
      default: return Icons.quiz_rounded;
    }
  }

  Color _getCategoryAccent(int index) {
    const accents = [
      Color(0xFF00BCD4),
      Color(0xFF66BB6A),
      Color(0xFFFFA726),
      Color(0xFFAB47BC),
      Color(0xFFEF5350),
      Color(0xFF42A5F5),
    ];
    return accents[index % accents.length];
  }

  @override
  Widget build(BuildContext context) {
    final session = UserSession();
    final quizProvider = Provider.of<QuizProvider>(context);
    final categories = quizProvider.categories
        .where((c) => c.grade == session.grade || session.grade == null)
        .toList();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      drawer: _buildDrawer(context, session),
      appBar: AppBar(
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0x2600897B),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.menu_rounded, color: ZekaLiteApp.kAccent, size: 22),
            ),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: const Text(
          'Zeka Lite',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: ZekaLiteApp.kAccent),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.05, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome card
              FadeInDown(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0x4000897B), Color(0x1400BCD4)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0x3300897B)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0x3300897B),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.waving_hand_rounded, color: ZekaLiteApp.kWarning, size: 28),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome, ${session.userName}!',
                                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: ZekaLiteApp.kTextPrimary),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  session.grade ?? 'N/A',
                                  style: const TextStyle(fontSize: 14, color: Color(0xB380CBC4)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _buildMiniStat(Icons.star_rounded, ZekaLiteApp.kWarning, '${session.totalScore}', 'Score'),
                          const SizedBox(width: 16),
                          _buildMiniStat(Icons.verified_rounded, ZekaLiteApp.kSuccess, '${session.quizzesPassed}', 'Passed'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              FadeInRight(
                delay: const Duration(milliseconds: 300),
                child: const Row(
                  children: [
                    Icon(Icons.bolt_rounded, color: ZekaLiteApp.kAccent, size: 24),
                    SizedBox(width: 8),
                    Text('Quiz Categories', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: ZekaLiteApp.kTextPrimary)),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              if (categories.isEmpty)
                FadeIn(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: ZekaLiteApp.kCardBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.inbox_rounded, size: 60, color: Color(0x4D80CBC4)),
                        SizedBox(height: 16),
                        Text('No categories available', style: TextStyle(color: Color(0x8080CBC4), fontSize: 16)),
                      ],
                    ),
                  ),
                )
              else ...[
                // Horizontal cards
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final accent = _getCategoryAccent(index);
                      return FadeInLeft(
                        delay: Duration(milliseconds: 200 + (index * 100)),
                        child: GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/setup', arguments: cat),
                          child: Container(
                            width: size.width * 0.55,
                            margin: EdgeInsets.only(left: index == categories.length - 1 ? 0 : 14),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: ZekaLiteApp.kCardBg,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: accent.withAlpha(64)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: accent.withAlpha(38),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(_getIcon(cat.iconName), size: 32, color: accent),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(cat.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: ZekaLiteApp.kTextPrimary)),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Icon(Icons.help_outline_rounded, size: 14, color: accent.withAlpha(179)),
                                        const SizedBox(width: 4),
                                        Text('${cat.questions.length} Q', style: const TextStyle(fontSize: 13, color: Color(0x9980CBC4))),
                                        const SizedBox(width: 12),
                                        Icon(Icons.arrow_forward_ios_rounded, size: 12, color: accent.withAlpha(128)),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 32),

                // Vertical list
                FadeInRight(
                  delay: const Duration(milliseconds: 500),
                  child: const Row(
                    children: [
                      Icon(Icons.grid_view_rounded, color: ZekaLiteApp.kAccent, size: 22),
                      SizedBox(width: 8),
                      Text('All Categories', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: ZekaLiteApp.kTextPrimary)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    final accent = _getCategoryAccent(index);
                    return FadeInUp(
                      delay: Duration(milliseconds: 600 + (index * 80)),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => Navigator.pushNamed(context, '/setup', arguments: cat),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: ZekaLiteApp.kCardBg,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: accent.withAlpha(30)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: accent.withAlpha(30),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(_getIcon(cat.iconName), color: accent, size: 26),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(cat.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: ZekaLiteApp.kTextPrimary)),
                                        const SizedBox(height: 4),
                                        Text('${cat.questions.length} questions', style: const TextStyle(fontSize: 12, color: Color(0x8080CBC4))),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.arrow_forward_ios_rounded, size: 16, color: accent.withAlpha(128)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, UserSession session) {
    return Drawer(
      backgroundColor: ZekaLiteApp.kSurface,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0x3300897B), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0x4D00897B),
                    ),
                    child: const Icon(Icons.person_rounded, size: 40, color: ZekaLiteApp.kAccent),
                  ),
                  const SizedBox(height: 14),
                  Text(session.userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: ZekaLiteApp.kTextPrimary)),
                  const SizedBox(height: 4),
                  Text(session.grade ?? 'N/A', style: const TextStyle(fontSize: 14, color: Color(0x9980CBC4))),
                ],
              ),
            ),
            const Divider(color: Color(0x1A00897B)),
            ListTile(
              leading: const Icon(Icons.home_rounded, color: ZekaLiteApp.kTextPrimary, size: 24),
              title: const Text('Home', style: TextStyle(color: ZekaLiteApp.kTextPrimary, fontWeight: FontWeight.w600)),
              onTap: () => Navigator.pop(context),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            ),
            const Spacer(),
            const Divider(color: Color(0x1A00897B)),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: ZekaLiteApp.kError, size: 24),
              title: const Text('Logout', style: TextStyle(color: ZekaLiteApp.kError, fontWeight: FontWeight.w600)),
              onTap: () {
                session.clearSession();
                Navigator.pushReplacementNamed(context, '/login');
              },
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            ),
            const SizedBox(height: 16),
            const Text('Zeka Lite v2.0', style: TextStyle(fontSize: 12, color: Color(0x4D80CBC4))),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, Color color, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withAlpha(38)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
                Text(label, style: const TextStyle(fontSize: 11, color: Color(0x8080CBC4))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
