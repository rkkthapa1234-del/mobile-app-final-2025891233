import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';

class MealDetailScreen extends StatefulWidget {
  // We only receive the id, then download the full recipe.
  final String mealId;

  const MealDetailScreen({super.key, required this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  Meal? meal;
  bool isFavorite = false;
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    loadMeal();
  }

  Future<void> loadMeal() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });
    try {
      final result = await MealApi().fetchMealDetails(widget.mealId);
      final saved = await FavoritesStorage().isFavorite(widget.mealId);
      if (!mounted) return;
      setState(() {
        meal = result;
        isFavorite = saved;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  Future<void> toggleFavorite() async {
    try {
      await FavoritesStorage().toggleFavorite(meal!);
      if (!mounted) return;
      setState(() {
        isFavorite = !isFavorite;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ready = !isLoading && !hasError && meal != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(ready ? meal!.name : 'Recipe'),
        actions: [
          if (ready)
            IconButton(
              icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
              color: isFavorite ? Colors.red : null,
              onPressed: toggleFavorite,
            ),
        ],
      ),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (hasError || meal == null) return ErrorView(onRetry: loadMeal);

    const heading = TextStyle(fontSize: 20, fontWeight: FontWeight.bold);
    return ListView(
      children: [
        Image.network(
          meal!.imageUrl,
          height: 260,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) =>
              const SizedBox(height: 260, child: Icon(Icons.restaurant, size: 80)),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                meal!.name,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.category, size: 20),
                  const SizedBox(width: 6),
                  Text(meal!.category),
                  const SizedBox(width: 24),
                  const Icon(Icons.public, size: 20),
                  const SizedBox(width: 6),
                  Expanded(child: Text(meal!.area)),
                ],
              ),
              const SizedBox(height: 24),
              const Text('Ingredients', style: heading),
              const SizedBox(height: 8),
              for (final item in meal!.ingredients)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text('•  $item'),
                ),
              const SizedBox(height: 24),
              const Text('Instructions', style: heading),
              const SizedBox(height: 8),
              Text(meal!.instructions, style: const TextStyle(height: 1.5)),
            ],
          ),
        ),
      ],
    );
  }
}
