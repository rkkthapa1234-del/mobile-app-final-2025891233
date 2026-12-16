// One recipe category, for example "Seafood".
class Category {
  final String name;
  final String imageUrl;

  Category({required this.name, required this.imageUrl});

  // Turns one JSON object from the API into a Category.
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      name: json['strCategory'] ?? '',
      imageUrl: json['strCategoryThumb'] ?? '',
    );
  }
}
