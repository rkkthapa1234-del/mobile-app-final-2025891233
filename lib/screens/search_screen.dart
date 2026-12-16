import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';
import '../widgets/meal_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final controller = TextEditingController();
  List<Meal> results = [];
  bool isLoading = false;
  bool hasError = false;
  String lastQuery = '';
  // Counts searches, so a slow old answer cannot replace a newer one.
  int requestNumber = 0;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> search() async {
    final query = controller.text.trim();
    if (query.isEmpty) return;

    requestNumber++;
    final myRequest = requestNumber;
    setState(() {
      lastQuery = query;
      isLoading = true;
      hasError = false;
    });
    try {
      final found = await MealApi().searchMeals(query);
      if (!mounted || myRequest != requestNumber) return;
      setState(() {
        results = found;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted || myRequest != requestNumber) return;
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) => search(),
              decoration: InputDecoration(
                hintText: 'Type a meal name, e.g. chicken',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: search,
                ),
              ),
            ),
          ),
          Expanded(child: buildResults()),
        ],
      ),
    );
  }

  Widget buildResults() {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (hasError) return ErrorView(onRetry: search);
    if (lastQuery.isEmpty) {
      return const Center(child: Text('Search for a recipe.'));
    }
    if (results.isEmpty) {
      return Center(child: Text('No meals found for "$lastQuery".'));
    }
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) => MealCard(meal: results[index]),
    );
  }
}
