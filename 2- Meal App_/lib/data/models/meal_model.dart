import 'dart:convert';

class MealModel {
  final String id;
  final String name;
  final String imageUrl;
  final double rating;
  final int calories;
  final int prepTime; // in minutes
  final String difficulty;
  final bool isVegan;
  final bool isHealthy;
  final bool isFavorite;
  final List<String> ingredients;
  final List<String> instructions;
  final List<String> tags;

  MealModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.calories,
    required this.prepTime,
    required this.difficulty,
    this.isVegan = false,
    this.isHealthy = false,
    this.isFavorite = false,
    required this.ingredients,
    required this.instructions,
    required this.tags,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'rating': rating,
      'calories': calories,
      'prepTime': prepTime,
      'difficulty': difficulty,
      'isVegan': isVegan ? 1 : 0,
      'isHealthy': isHealthy ? 1 : 0,
      'isFavorite': isFavorite ? 1 : 0,
      'ingredients': jsonEncode(ingredients),
      'instructions': jsonEncode(instructions),
      'tags': jsonEncode(tags),
    };
  }

  factory MealModel.fromMap(Map<String, dynamic> map) {
    return MealModel(
      id: map['id'],
      name: map['name'],
      imageUrl: map['imageUrl'],
      rating: map['rating'],
      calories: map['calories'],
      prepTime: map['prepTime'],
      difficulty: map['difficulty'],
      isVegan: map['isVegan'] == 1,
      isHealthy: map['isHealthy'] == 1,
      isFavorite: map['isFavorite'] == 1,
      ingredients: List<String>.from(jsonDecode(map['ingredients'])),
      instructions: List<String>.from(jsonDecode(map['instructions'])),
      tags: List<String>.from(jsonDecode(map['tags'])),
    );
  }
}
