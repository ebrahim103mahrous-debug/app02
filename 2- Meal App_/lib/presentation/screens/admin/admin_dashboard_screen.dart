import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'tabs/admin_overview_tab.dart';
import 'tabs/admin_meals_tab.dart';
import 'tabs/admin_categories_tab.dart';
import 'tabs/admin_customization_tab.dart';
import 'tabs/admin_orders_tab.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _tabs = [
    const AdminOverviewTab(),
    const AdminMealsTab(),
    const AdminCategoriesTab(),
    const AdminCustomizationTab(),
    const AdminOrdersTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    if (isDesktop) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        body: Row(
          children: [
            // Sidebar
            Container(
              width: 250,
              color: AppTheme.textColor, // #1A1A24
              child: _buildSidebarContent(),
            ),
            // Main Content Area
            Expanded(
              child: Column(
                children: [
                  // Top Header
                  Container(
                    height: 80,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 2))
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _getTabTitle(),
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const CircleAvatar(
                          backgroundColor: AppTheme.primaryColor,
                          child: Icon(Icons.admin_panel_settings, color: Colors.white),
                        )
                      ],
                    ),
                  ),
                  // Tab Content
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      child: _tabs[_selectedIndex],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Mobile Layout
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.textColor,
        title: Text(_getTabTitle(), style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: CircleAvatar(
              backgroundColor: AppTheme.primaryColor,
              child: Icon(Icons.admin_panel_settings, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: AppTheme.textColor,
        child: _buildSidebarContent(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _tabs[_selectedIndex],
      ),
    );
  }

  Widget _buildSidebarContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(24.0),
          child: Text(
            'لوحة التحكم',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        _buildNavItem(0, Icons.dashboard_outlined, 'لوحة القيادة'),
        _buildNavItem(1, Icons.restaurant_menu, 'إدارة الوجبات'),
        _buildNavItem(2, Icons.category_outlined, 'التصنيفات والفلاتر'),
        _buildNavItem(3, Icons.palette_outlined, 'تخصيص الواجهة'),
        _buildNavItem(4, Icons.shopping_bag_outlined, 'إدارة الطلبات'),
        const Spacer(),
        ListTile(
          leading: const Icon(Icons.exit_to_app, color: Colors.white54),
          title: const Text('العودة للتطبيق', style: TextStyle(color: Colors.white54)),
          onTap: () {
            // If in mobile drawer, pop drawer first then screen
            if (MediaQuery.of(context).size.width < 800) {
              Navigator.pop(context);
            }
            Navigator.pop(context);
          },
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  String _getTabTitle() {
    switch (_selectedIndex) {
      case 0: return 'نظرة عامة';
      case 1: return 'إدارة الوجبات';
      case 2: return 'التصنيفات والفلاتر';
      case 3: return 'تخصيص الواجهة';
      case 4: return 'إدارة الطلبات';
      default: return '';
    }
  }

  Widget _buildNavItem(int index, IconData icon, String title) {
    final isSelected = _selectedIndex == index;
    return ListTile(
      leading: Icon(icon, color: isSelected ? AppTheme.primaryColor : Colors.white70),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.white70,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedTileColor: Colors.white.withOpacity(0.05),
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
        if (MediaQuery.of(context).size.width < 800) {
          Navigator.pop(context); // Close drawer on mobile
        }
      },
    );
  }
}
