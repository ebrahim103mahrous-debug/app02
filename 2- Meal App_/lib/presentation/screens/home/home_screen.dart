import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../data/models/meal_model.dart';
import '../../../data/adapters/meal_api_adapter.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/factory/meal_factory.dart';
import 'widgets/filter_bottom_sheet.dart';
import '../admin/admin_dashboard_screen.dart';

import '../../../data/local/database_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<String> categories = [];
  int selectedCategoryIndex = 0;
  List<MealModel> meals = [];
  List<String> tags = [];
  String greetingText = 'ماذا تشتهي اليوم؟';
  List<Map<String, dynamic>> banners = [];
  bool isLoading = true;

  final List<MealModel> dummyMeals = [
    MealApiAdapter.fromJson({
      'meal_id': '1',
      'translated_name': {'ar': 'سلطة الكينوا الصحية'},
      'image_url': 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=800',
      'rate_val': 4.8,
      'nutri_val': {'calories': 320},
      'preparation_time': 15,
      'difficulty_level': 'سهل',
      'tags': ['healthy', 'vegan'],
      'ingredients_list': ['كينوا', 'طماطم كرزية', 'خيار', 'زيت زيتون', 'عصير ليمون'],
      'steps': ['اغسل الكينوا جيداً واطبخها', 'قطع الخضروات لقطع صغيرة', 'اخلط جميع المكونات وأضف التتبيلة'],
    }),
    MealApiAdapter.fromJson({
      'meal_id': '2',
      'translated_name': {'ar': 'بيتزا مارغريتا'},
      'image_url': 'https://images.unsplash.com/photo-1604068549290-dea0e4a30536?w=800',
      'rate_val': 4.5,
      'nutri_val': {'calories': 850},
      'preparation_time': 45,
      'difficulty_level': 'متوسط',
      'tags': [],
      'ingredients_list': ['عجينة بيتزا', 'صلصة طماطم', 'جبنة موزاريلا', 'ريحان طازج'],
      'steps': ['افرد العجينة', 'ضع الصلصة والجبن', 'اخبزها في الفرن لمدة 15 دقيقة'],
    }),
  ];

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => FilterBottomSheet(
        availableTags: tags,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    setState(() => isLoading = true);
    final dbMeals = await DatabaseHelper.instance.getAllMeals();
    final dbCategories = await DatabaseHelper.instance.getCategories();
    final dbTags = await DatabaseHelper.instance.getTags();
    final greeting = await DatabaseHelper.instance.getSetting('greeting', 'ماذا تشتهي اليوم؟');
    final bannersJson = await DatabaseHelper.instance.getSetting('banners', '[]');
    
    List<Map<String, dynamic>> parsedBanners = [];
    try {
      parsedBanners = List<Map<String, dynamic>>.from(jsonDecode(bannersJson)).where((b) => b['isActive'] == true).toList();
    } catch (_) {}

    if (dbMeals.isEmpty) {
      // If DB is empty, insert dummy data
      for (var meal in dummyMeals) {
        await DatabaseHelper.instance.insertMeal(meal);
      }
      meals = await DatabaseHelper.instance.getAllMeals();
    } else {
      meals = dbMeals;
    }
    
    setState(() {
      categories = dbCategories;
      tags = dbTags;
      greetingText = greeting;
      banners = parsedBanners;
      isLoading = false;
    });
  }

  List<MealModel> get filteredMeals {
    if (categories.isEmpty || meals.isEmpty) return meals;
    final selectedCat = categories[selectedCategoryIndex];
    if (selectedCat == 'الكل') return meals;
    return meals.where((meal) => meal.tags.contains(selectedCat)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120.0,
            floating: true,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              title: Text(greetingText, style: const TextStyle(color: AppTheme.textColor)),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: GestureDetector(
                  onTap: () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminDashboardScreen()));
                    _loadMeals();
                  },
                  child: CircleAvatar(
                    backgroundColor: Colors.grey[200],
                    child: const Icon(Icons.admin_panel_settings, color: Colors.grey),
                  ),
                ),
              ),
            ],
            leading: IconButton(
              icon: const Icon(Icons.menu_rounded, color: AppTheme.textColor),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          if (banners.isNotEmpty)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 180,
                child: PageView.builder(
                  itemCount: banners.length,
                  controller: PageController(viewportFraction: 0.9),
                  itemBuilder: (context, index) {
                    final banner = banners[index];
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        image: DecorationImage(
                          image: banner['imageUrl'].startsWith('data:image') 
                              ? MemoryImage(base64Decode(banner['imageUrl'].split(',').last)) as ImageProvider
                              : NetworkImage(banner['imageUrl']),
                          fit: BoxFit.cover,
                        ),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                        alignment: Alignment.bottomRight,
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          banner['title'],
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const TextField(
                        decoration: InputDecoration(
                          hintText: 'ابحث عن وجبتك المفضلة...',
                          prefixIcon: Icon(Icons.search, color: Colors.grey),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: _showFilterBottomSheet,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryColor.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: const Icon(Icons.tune, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final isSelected = selectedCategoryIndex == index;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCategoryIndex = index;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.primaryColor : Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: isSelected
                            ? [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]
                            : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        categories[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[700],
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            sliver: isLoading 
              ? const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()))
              : filteredMeals.isEmpty
                  ? const SliverToBoxAdapter(child: Center(child: Text('لا توجد وجبات متاحة في هذا التصنيف.')))
                  : SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.7,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final meal = filteredMeals[index];
                          return MealFactory.createMealCard(
                            context, 
                            meal,
                            onFavoriteToggle: () async {
                              await DatabaseHelper.instance.toggleFavorite(meal.id, meal.isFavorite);
                              _loadMeals(); // Refresh list to reflect changes
                            },
                          );
                        },
                        childCount: filteredMeals.length,
                      ),
                    ),
          ),
        ],
      ),
    );
  }
}
