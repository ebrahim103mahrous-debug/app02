import 'package:flutter/material.dart';
import '../../../data/models/meal_model.dart';
import '../../../data/models/cart_item_model.dart';
import '../../../data/local/database_helper.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/builder/meal_detail_screen_builder.dart';

class MealDetailsScreen extends StatelessWidget {
  final MealModel meal;

  const MealDetailsScreen({Key? key, required this.meal}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final builder = MealDetailScreenBuilder(meal: meal, context: context)
        .buildHeader()
        .buildNutritionRow()
        .buildIngredients()
        .buildInstructions();

    return Scaffold(
      body: CustomScrollView(
        slivers: builder.build(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final cartItem = CartItemModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            mealId: meal.id,
            mealName: meal.name,
            imageUrl: meal.imageUrl,
            price: 15.99, // Static price for demo
            quantity: 1,
          );
          await DatabaseHelper.instance.insertCartItem(cartItem);
          
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تمت الإضافة إلى سلة الطلبات بنجاح!'),
                backgroundColor: AppTheme.accentColor,
              ),
            );
          }
        },
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
        label: const Text('أضف للسلة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
