import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../widgets/meal_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Meal> favorites = [];
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      final saved = await FavoritesStorage().getFavorites();
      if (!mounted) return;
      setState(() {
        favorites = saved;
        isLoading = false;
        hasError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        hasError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Could not read your favorites.'),
            const SizedBox(height: 16),
            FilledButton(onPressed: loadFavorites, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (favorites.isEmpty) {
      return const Center(
        child: Text('No favorites yet.\nTap the heart on a recipe to save it.',
            textAlign: TextAlign.center),
      );
    }
    return ListView.builder(
      itemCount: favorites.length,
      itemBuilder: (context, index) => MealCard(
        meal: favorites[index],
        // Reload, because the user may have un-hearted the meal.
        onReturn: loadFavorites,
      ),
    );
  }
}
