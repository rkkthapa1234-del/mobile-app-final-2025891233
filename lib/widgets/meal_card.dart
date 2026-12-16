import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../screens/meal_detail_screen.dart';

// One row in a list of meals. Used by the meal list, search and favorites.
class MealCard extends StatelessWidget {
  final Meal meal;
  // Called when the user comes back from the detail screen.
  final VoidCallback? onReturn;

  const MealCard({super.key, required this.meal, this.onReturn});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            meal.imageUrl,
            width: 56,
            height: 56,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) =>
                const SizedBox(width: 56, child: Icon(Icons.restaurant)),
          ),
        ),
        title: Text(meal.name),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MealDetailScreen(mealId: meal.id),
            ),
          );
          onReturn?.call();
        },
      ),
    );
  }
}
