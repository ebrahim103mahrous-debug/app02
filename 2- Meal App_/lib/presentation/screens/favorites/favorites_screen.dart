import 'package:flutter/material.dart';
import '../../../data/models/meal_model.dart';
import '../../../data/local/database_helper.dart';
import '../../widgets/factory/meal_factory.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<MealModel> favoriteMeals = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => isLoading = true);
    final meals = await DatabaseHelper.instance.getFavoriteMeals();
    setState(() {
      favoriteMeals = meals;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المفضلة'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : favoriteMeals.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadFavorites,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: favoriteMeals.length,
                    itemBuilder: (context, index) {
                      final meal = favoriteMeals[index];
                      return MealFactory.createMealCard(
                        context, 
                        meal,
                        onFavoriteToggle: () async {
                          await DatabaseHelper.instance.toggleFavorite(meal.id, meal.isFavorite);
                          _loadFavorites(); // Refresh list to remove it from view
                        },
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'لا توجد وجبات مفضلة بعد',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
