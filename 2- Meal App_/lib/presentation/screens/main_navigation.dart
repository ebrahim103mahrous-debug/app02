import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'home/home_screen.dart';
import 'favorites/favorites_screen.dart';
import 'cart/cart_screen.dart';
import '../../data/local/database_helper.dart';
import 'package:flutter/cupertino.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({Key? key}) : super(key: key);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  List<Widget> get _screens => [
    HomeScreen(key: UniqueKey()),
    FavoritesScreen(key: UniqueKey()),
    CartScreen(key: UniqueKey()),
  ];

  @override
  void initState() {
    super.initState();
    DatabaseHelper.instance.initCounts();
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    Navigator.pop(context); // Close the drawer
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: Container(
          color: Colors.white,
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(
                  color: AppTheme.primaryColor,
                ),
                accountName: const Text(
                  'نكهة - Flavor',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
                accountEmail: const Text('استكشف أشهى الأطباق'),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Image.asset('assets/images/logo.png'),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _buildDrawerItem(
                icon: CupertinoIcons.home,
                title: 'الرئيسية',
                index: 0,
              ),
              ValueListenableBuilder<int>(
                valueListenable: DatabaseHelper.instance.favoritesCountNotifier,
                builder: (context, count, child) => _buildDrawerItem(
                  icon: CupertinoIcons.heart,
                  title: 'المفضلة',
                  index: 1,
                  badgeCount: count,
                ),
              ),
              ValueListenableBuilder<int>(
                valueListenable: DatabaseHelper.instance.cartCountNotifier,
                builder: (context, count, child) => _buildDrawerItem(
                  icon: CupertinoIcons.bag,
                  title: 'السلة',
                  index: 2,
                  badgeCount: count,
                ),
              ),
              const Spacer(),
              const Divider(),
              ListTile(
                leading: const Icon(CupertinoIcons.info_circle, color: Colors.grey),
                title: const Text('عن التطبيق', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
                onTap: () {},
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: _screens[_currentIndex],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required int index,
    int badgeCount = 0,
  }) {
    final isSelected = _currentIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? AppTheme.primaryColor : AppTheme.textColor,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? AppTheme.primaryColor : AppTheme.textColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            fontSize: 16,
          ),
        ),
        trailing: badgeCount > 0
            ? Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppTheme.accentColor,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  badgeCount.toString(),
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              )
            : null,
        onTap: () => _onItemTapped(index),
      ),
    );
  }
}
