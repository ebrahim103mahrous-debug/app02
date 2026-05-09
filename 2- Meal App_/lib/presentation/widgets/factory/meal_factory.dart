import 'package:flutter/material.dart';
import '../../../data/models/meal_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../screens/details/meal_details_screen.dart';
import '../custom_image.dart';

abstract class MealWidget {
  Widget buildWidget(BuildContext context);
}

class MealFactory {
  static Widget createMealCard(BuildContext context, MealModel meal, {VoidCallback? onFavoriteToggle}) {
    if (meal.isVegan) {
      return VeganMealCard(meal: meal, onFavoriteToggle: onFavoriteToggle).buildWidget(context);
    } else if (meal.isHealthy) {
      return HealthyMealCard(meal: meal, onFavoriteToggle: onFavoriteToggle).buildWidget(context);
    } else {
      return StandardMealCard(meal: meal, onFavoriteToggle: onFavoriteToggle).buildWidget(context);
    }
  }
}

class StandardMealCard implements MealWidget {
  final MealModel meal;
  final VoidCallback? onFavoriteToggle;
  StandardMealCard({required this.meal, this.onFavoriteToggle});

  @override
  Widget buildWidget(BuildContext context) {
    return _BaseMealCard(
      meal: meal,
      badge: null,
      onFavoriteToggle: onFavoriteToggle,
    );
  }
}

class VeganMealCard implements MealWidget {
  final MealModel meal;
  final VoidCallback? onFavoriteToggle;
  VeganMealCard({required this.meal, this.onFavoriteToggle});

  @override
  Widget buildWidget(BuildContext context) {
    return _BaseMealCard(
      meal: meal,
      onFavoriteToggle: onFavoriteToggle,
      badge: Positioned(
        top: 12,
        left: 12,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.accentColor.withOpacity(0.9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.eco, color: Colors.white, size: 16),
              SizedBox(width: 4),
              Text('نباتي', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

class HealthyMealCard implements MealWidget {
  final MealModel meal;
  final VoidCallback? onFavoriteToggle;
  HealthyMealCard({required this.meal, this.onFavoriteToggle});

  @override
  Widget buildWidget(BuildContext context) {
    return _BaseMealCard(
      meal: meal,
      onFavoriteToggle: onFavoriteToggle,
      badge: Positioned(
        top: 12,
        left: 12,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.blueAccent.withOpacity(0.9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_fire_department, color: Colors.white, size: 16),
              const SizedBox(width: 4),
              Text('${meal.calories} سعرة', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BaseMealCard extends StatelessWidget {
  final MealModel meal;
  final Widget? badge;
  final VoidCallback? onFavoriteToggle;

  const _BaseMealCard({required this.meal, this.badge, this.onFavoriteToggle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => MealDetailsScreen(meal: meal),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: 'meal_image_${meal.id}',
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: CustomImage(
                      imageUrl: meal.imageUrl,
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                if (badge != null) badge!,
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: BackdropFilter(
                      filter: ColorFilter.mode(Colors.black.withOpacity(0.1), BlendMode.srcOver),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 12),
                            const SizedBox(width: 2),
                            Text(meal.rating.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                        )
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(
                        meal.isFavorite ? Icons.favorite : Icons.favorite_border, 
                        color: AppTheme.primaryColor
                      ),
                      onPressed: onFavoriteToggle ?? () {},
                      iconSize: 20,
                      padding: const EdgeInsets.all(8),
                      constraints: const BoxConstraints(),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.timer_outlined, size: 12, color: Colors.grey[600]),
                        const SizedBox(width: 2),
                        Text('${meal.prepTime} د', style: TextStyle(color: Colors.grey[600], fontSize: 10)),
                        const SizedBox(width: 8),
                        Icon(Icons.restaurant_menu, size: 12, color: Colors.grey[600]),
                        const SizedBox(width: 2),
                        Text(meal.difficulty, style: TextStyle(color: Colors.grey[600], fontSize: 10)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
