import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../main.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final menuItems = [
      _MenuItem('Content', Icons.dashboard_customize_rounded, const Color(0xFF00BCD4), '/manage_categories'),
      _MenuItem('Students', Icons.people_rounded, const Color(0xFF42A5F5), '/manage_users'),
      _MenuItem('Grades', Icons.school_rounded, const Color(0xFF66BB6A), '/manage_grades'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: ZekaLiteApp.kAccent)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.05, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeInDown(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0x2600897B),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0x3300897B)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shield_rounded, color: ZekaLiteApp.kAccent, size: 32),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Admin Panel', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: ZekaLiteApp.kTextPrimary)),
                          SizedBox(height: 4),
                          Text('Manage content & users', style: TextStyle(fontSize: 13, color: ZekaLiteApp.kTextSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            ...menuItems.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              return FadeInUp(
                delay: Duration(milliseconds: 200 + (i * 100)),
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, item.route),
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: ZekaLiteApp.kCardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: item.color.withAlpha(38)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: item.color.withAlpha(26), borderRadius: BorderRadius.circular(14)),
                          child: Icon(item.icon, color: item.color, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(child: Text(item.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: ZekaLiteApp.kTextPrimary))),
                        Icon(Icons.arrow_forward_ios_rounded, size: 16, color: item.color.withAlpha(128)),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 24),
            FadeInUp(
              delay: const Duration(milliseconds: 600),
              child: SizedBox(
                width: double.infinity, height: 56,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0x4DEF5350)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                  icon: const Icon(Icons.logout_rounded, color: ZekaLiteApp.kError),
                  label: const Text('Logout', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ZekaLiteApp.kError)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem {
  final String title;
  final IconData icon;
  final Color color;
  final String route;
  const _MenuItem(this.title, this.icon, this.color, this.route);
}
