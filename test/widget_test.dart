import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/models/meal.dart';

void main() {
  test('Meal.fromJson keeps only non-empty ingredients', () {
    final meal = Meal.fromJson({
      'idMeal': '1',
      'strMeal': 'Test',
      'strIngredient1': 'water',
      'strMeasure1': '1 cup',
      'strIngredient2': '',
      'strIngredient3': null,
    });
    expect(meal.ingredients, ['1 cup water']);
  });
}
