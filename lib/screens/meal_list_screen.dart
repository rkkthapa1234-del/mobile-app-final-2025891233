import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';
import '../widgets/meal_card.dart';

class MealListScreen extends StatefulWidget {
  // Passed in from the Home screen.
  final String category;

  const MealListScreen({super.key, required this.category});

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  List<Meal> meals = [];
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    loadMeals();
  }

  Future<void> loadMeals() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });
    try {
      final result = await MealApi().fetchMealsByCategory(widget.category);
      if (!mounted) return;
      setState(() {
        meals = result;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (hasError) return ErrorView(onRetry: loadMeals);
    if (meals.isEmpty) return const Center(child: Text('No meals found.'));

    return ListView.builder(
      itemCount: meals.length,
      itemBuilder: (context, index) => MealCard(meal: meals[index]),
    );
  }
}
