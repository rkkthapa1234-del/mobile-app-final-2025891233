// One meal. The list endpoint only gives id, name and image,
// so the other fields stay empty until we load the details.
class Meal {
  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients;

  Meal({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.ingredients = const [],
  });

  // Turns JSON into a Meal. "??" means: if it is null, use this instead.
  factory Meal.fromJson(Map<String, dynamic> json) {
    // The API gives 20 separate fields, so we collect them into one list.
    final ingredients = <String>[];
    for (int i = 1; i <= 20; i++) {
      final name = json['strIngredient$i'];
      final measure = json['strMeasure$i'];
      if (name != null && name.toString().trim().isNotEmpty) {
        final text = '${(measure ?? '').toString().trim()} ${name.toString().trim()}';
        ingredients.add(text.trim());
      }
    }

    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      imageUrl: json['strMealThumb'] ?? '',
      category: json['strCategory'] ?? '',
      area: json['strArea'] ?? '',
      instructions: json['strInstructions'] ?? '',
      ingredients: ingredients,
    );
  }

  // The opposite of fromJson, for saving a favorite.
  // We only save what the favorites list needs to show.
  Map<String, dynamic> toJson() {
    return {'idMeal': id, 'strMeal': name, 'strMealThumb': imageUrl};
  }
}
