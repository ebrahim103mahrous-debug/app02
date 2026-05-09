import '../models/meal_model.dart';

class MealApiAdapter {
  static MealModel fromJson(Map<String, dynamic> json) {
    return MealModel(
      id: json['meal_id']?.toString() ?? '',
      name: json['translated_name']?['ar'] ?? json['meal_title_en'] ?? 'وجبة غير معروفة',
      imageUrl: json['image_url'] ?? 'https://via.placeholder.com/400x300?text=No+Image',
      rating: (json['rate_val'] ?? 0.0).toDouble(),
      calories: json['nutri_val']?['calories'] ?? 0,
      prepTime: json['preparation_time'] ?? 0,
      difficulty: json['difficulty_level'] ?? 'سهل',
      isVegan: json['tags']?.contains('vegan') ?? false,
      isHealthy: json['tags']?.contains('healthy') ?? false,
      ingredients: List<String>.from(json['ingredients_list'] ?? []),
      instructions: List<String>.from(json['steps'] ?? []),
      tags: List<String>.from(json['tags'] ?? []),
    );
  }
}
