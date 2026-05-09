import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app_flutter/providers/auth_provider.dart';
import 'package:shop_app_flutter/screens/auth/login_screen.dart';
import 'package:shop_app_flutter/screens/home/stats_tab.dart';
import 'package:shop_app_flutter/screens/orders/orders_tab.dart';
import 'package:shop_app_flutter/screens/products/products_tab.dart';
import 'package:shop_app_flutter/screens/settings/settings_tab.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = const [
    StatsTab(),
    OrdersTab(),
    ProductsTab(),
    SettingsTab(),
  ];

  final List<String> _titles = const [
    'التقارير',
    'الطلبات',
    'القائمة',
    'الإعدادات',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex], style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      drawer: Drawer(
        child: Container(
          color: Theme.of(context).primaryColor,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.secondary.withOpacity(0.3))),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.diamond_outlined, size: 60, color: Theme.of(context).colorScheme.secondary),
                    const SizedBox(height: 10),
                    Text(
                      'AURA BOUTIQUE',
                      style: TextStyle(color: Theme.of(context).colorScheme.secondary, letterSpacing: 4, fontWeight: FontWeight.w300),
                    ),
                  ],
                ),
              ),
              _buildDrawerItem(icon: Icons.bar_chart, title: 'التقارير', index: 0),
              _buildDrawerItem(icon: Icons.list_alt, title: 'الطلبات', index: 1),
              _buildDrawerItem(icon: Icons.grid_view, title: 'القائمة', index: 2),
              _buildDrawerItem(icon: Icons.settings, title: 'الإعدادات', index: 3),
              const Divider(color: Colors.white24, indent: 20, endIndent: 20),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text('تسجيل خروج', style: TextStyle(color: Colors.redAccent)),
                onTap: () async {
                  await Provider.of<AuthProvider>(context, listen: false).signOut();
                  if (context.mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
      body: _tabs[_currentIndex],
    );
  }

  Widget _buildDrawerItem({required IconData icon, required String title, required int index}) {
    final isSelected = _currentIndex == index;
    return ListTile(
      leading: Icon(icon, color: isSelected ? Theme.of(context).colorScheme.secondary : Colors.white70),
      title: Text(title, style: TextStyle(color: isSelected ? Theme.of(context).colorScheme.secondary : Colors.white70, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      selectedTileColor: Colors.white.withOpacity(0.05),
      onTap: () {
        setState(() => _currentIndex = index);
        Navigator.pop(context); // Close drawer
      },
    );
  }
}
