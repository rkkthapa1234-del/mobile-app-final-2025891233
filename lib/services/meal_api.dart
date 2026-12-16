import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

// All communication with TheMealDB happens in this class.
class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  // Sends a GET request and returns the decoded JSON.
  Future<Map<String, dynamic>> _get(String path) async {
    final response = await http
        .get(Uri.parse('$baseUrl/$path'))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Server error: ${response.statusCode}');
    }
    return jsonDecode(response.body);
  }

  Future<List<Category>> fetchCategories() async {
    final data = await _get('categories.php');
    final List list = data['categories'] ?? [];
    return list.map((json) => Category.fromJson(json)).toList();
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final data = await _get('filter.php?c=${Uri.encodeQueryComponent(category)}');
    final List list = data['meals'] ?? [];
    return list.map((json) => Meal.fromJson(json)).toList();
  }

  Future<List<Meal>> searchMeals(String query) async {
    final data = await _get('search.php?s=${Uri.encodeQueryComponent(query)}');
    // When nothing is found the API returns null, so we use [] instead.
    final List list = data['meals'] ?? [];
    return list.map((json) => Meal.fromJson(json)).toList();
  }

  Future<Meal> fetchMealDetails(String id) async {
    final data = await _get('lookup.php?i=$id');
    final List list = data['meals'] ?? [];
    if (list.isEmpty) {
      throw Exception('Meal not found');
    }
    return Meal.fromJson(list.first);
  }
}
