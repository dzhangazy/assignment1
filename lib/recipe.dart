class Recipe {
  String label;
  String imageUrl;
  int servings;
  List<Ingredient> ingredients;
  bool isFavorite;
  String category;

  Recipe(
      this.label,
      this.imageUrl,
      this.servings,
      this.ingredients, {
        this.isFavorite = false,
        this.category = 'Main',
      });

  static List<Recipe> samples = [
    Recipe(
      'Spaghetti and Meatballs',
      'assets/recipe1.jpg',
      4,
      [
        Ingredient(1, 'box', 'Spaghetti',),
        Ingredient(4, '', 'Frozen Meatballs',),
        Ingredient(0.5, 'jar', 'sauce',),
      ],
      category: 'Main',
    ),
    Recipe(
      'Tomato Soup',
      'assets/recipe2.jpg',
      2,
      [
        Ingredient(1, 'can', 'Tomato Soup',),
      ],
      category: 'Soup',
    ),
    Recipe(
      'Grilled Cheese',
      'assets/recipe3.jpg',
      1,
      [
        Ingredient(2, 'slices', 'Cheese',),
        Ingredient(2, 'slices', 'Bread',),
      ],
      category: 'Main',
    ),
    Recipe(
      'Chocolate Chip Cookies',
      'assets/recipe4.jpg',
      24,
      [
        Ingredient(4, 'cups', 'flour',),
        Ingredient(2, 'cups', 'sugar',),
        Ingredient(0.5, 'cups', 'chocolate chips',),
      ],
      category: 'Dessert',
    ),
    Recipe(
      'Taco Salad',
      'assets/recipe5.jpg',
      1,
      [
        Ingredient(4, 'oz', 'nachos',),
        Ingredient(3, 'oz', 'taco meat',),
        Ingredient(0.5, 'cup', 'cheese',),
        Ingredient(0.25, 'cup', 'chopped tomatoes',),
      ],
      category: 'Salad',
    ),
    Recipe(
      'Hawaiian Pizza',
      'assets/recipe6.jpg',
      4,
      [
        Ingredient(1, 'item', 'pizza',),
        Ingredient(1, 'cup', 'pineapple',),
        Ingredient(8, 'oz', 'ham',),
      ],
      category: 'Main',
    ),
  ];
}

class Ingredient {
  double quantity;
  String measure;
  String name;
  Ingredient(
      this.quantity,
      this.measure,
      this.name,
      );
}
