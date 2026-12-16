import 'package:flutter/material.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';

// Change these to personalize the app.
const String appName = 'Yummy Book';
const Color themeColor = Colors.deepOrange;
const String studentName = 'YOUR NAME';
const String studentId = 'YOUR STUDENT ID';

void main() {
  runApp(const RecipeApp());
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: themeColor),
      home: const MainPage(),
    );
  }
}

// Holds the bottom navigation bar and shows the selected tab.
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    // Only the selected screen is built, so Favorites reloads
    // from storage every time the user opens that tab.
    final screens = [
      const HomeScreen(),
      const SearchScreen(),
      const FavoritesScreen(),
    ];

    return Scaffold(
      body: screens[selectedTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() {
            selectedTab = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'Favorites'),
        ],
      ),
    );
  }
}
