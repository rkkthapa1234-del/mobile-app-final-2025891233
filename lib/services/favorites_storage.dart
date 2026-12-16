import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';

// Saves favorite meals on the device.
// shared_preferences can store a list of strings,
// so each meal is converted to a JSON string.
class FavoritesStorage {
  static const String key = 'favorites';

  Future<List<Meal>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(key) ?? [];
    return saved.map((text) => Meal.fromJson(jsonDecode(text))).toList();
  }

  Future<bool> isFavorite(String id) async {
    final favorites = await getFavorites();
    return favorites.any((meal) => meal.id == id);
  }

  // Removes the meal if it is already saved, otherwise adds it.
  Future<void> toggleFavorite(Meal meal) async {
    final favorites = await getFavorites();
    if (favorites.any((m) => m.id == meal.id)) {
      favorites.removeWhere((m) => m.id == meal.id);
    } else {
      favorites.add(meal);
    }
    final prefs = await SharedPreferences.getInstance();
    final texts = favorites.map((m) => jsonEncode(m.toJson())).toList();
    await prefs.setStringList(key, texts);
  }
}
