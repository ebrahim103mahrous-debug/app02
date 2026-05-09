import 'package:flutter/material.dart';
import '../../../data/models/meal_model.dart';
import '../../../core/theme/app_theme.dart';
import '../custom_image.dart';

class MealDetailScreenBuilder {
  final MealModel meal;
  final BuildContext context;
  final List<Widget> _screenParts = [];

  MealDetailScreenBuilder({required this.meal, required this.context});

  MealDetailScreenBuilder buildHeader() {
    _screenParts.add(
      SliverAppBar(
        expandedHeight: 300.0,
        pinned: true,
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: FlexibleSpaceBar(
          title: Text(
            meal.name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              shadows: [Shadow(color: Colors.black54, blurRadius: 10)],
            ),
          ),
          background: Hero(
            tag: 'meal_image_${meal.id}',
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomImage(
                  imageUrl: meal.imageUrl,
                  fit: BoxFit.cover,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.3),
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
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
    return this;
  }

  MealDetailScreenBuilder buildNutritionRow() {
    _screenParts.add(
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNutritionItem(Icons.local_fire_department, '${meal.calories}', 'سعرة'),
              _buildNutritionItem(Icons.timer, '${meal.prepTime}', 'دقيقة'),
              _buildNutritionItem(Icons.restaurant_menu, meal.difficulty, 'مستوى'),
            ],
          ),
        ),
      ),
    );
    return this;
  }

  Widget _buildNutritionItem(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primaryColor),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        ],
      ),
    );
  }

  MealDetailScreenBuilder buildIngredients() {
    _screenParts.add(
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('المكونات', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              ...meal.ingredients.map((ingredient) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.accentColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check, size: 16, color: AppTheme.accentColor),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(ingredient, style: Theme.of(context).textTheme.bodyLarge)),
                      ],
                    ),
                  )),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
    return this;
  }

  MealDetailScreenBuilder buildInstructions() {
    _screenParts.add(
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('طريقة التحضير', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              ...meal.instructions.asMap().entries.map((entry) {
                int index = entry.key;
                String step = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppTheme.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: Text(step, style: const TextStyle(height: 1.5)),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 80), // For FAB space
            ],
          ),
        ),
      ),
    );
    return this;
  }

  List<Widget> build() {
    return _screenParts;
  }
}
