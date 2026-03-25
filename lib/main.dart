import 'package:flutter/material.dart';
import 'recipe_detail.dart';
import 'recipe.dart';
import 'dart:math' as math;

void main() => runApp(const YummyApp());

class YummyApp extends StatefulWidget {
  const YummyApp({super.key});
  @override
  State<YummyApp> createState() => _YummyAppState();
}

class _YummyAppState extends State<YummyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() => setState(() => _themeMode =
      _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light);

  @override
  Widget build(BuildContext context) {
    final seedColor = Colors.green;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seedColor), useMaterial3: true),
      darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seedColor, brightness: Brightness.dark), useMaterial3: true),
      home: MyHomePage(title: 'Yummy Recipes', onThemeChanged: _toggleTheme, currentThemeMode: _themeMode),
    );
  }
}

class MyHomePage extends StatefulWidget {
  final String title;
  final VoidCallback onThemeChanged;
  final ThemeMode currentThemeMode;

  const MyHomePage({super.key, required this.title, required this.onThemeChanged, required this.currentThemeMode});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;
  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Main', 'Soup', 'Dessert', 'Salad'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 1 ? 'Favorites' : _selectedIndex == 2 ? 'Restaurants' : widget.title),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(widget.currentThemeMode == ThemeMode.light ? Icons.dark_mode : Icons.light_mode),
            onPressed: widget.onThemeChanged,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: _selectedIndex == 2 ? null : FloatingActionButton(
        onPressed: () => showSearch(context: context, delegate: RecipeSearchDelegate(allRecipes: Recipe.samples)),
        child: const Icon(Icons.search),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorites'),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant), label: 'Restaurants'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_selectedIndex == 2) return _buildRestaurantList();

    final recipes = Recipe.samples.where((r) {
      if (_selectedIndex == 1 && !r.isFavorite) return false;
      if (_selectedCategory != 'All' && r.category != _selectedCategory) return false;
      return true;
    }).toList();

    return Column(
      children: [
        if (_selectedIndex == 0) SizedBox(
          height: 200,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: _categories.map((c) => _categoryCard(c)).toList(),
          ),
        ),
        Expanded(
          child: recipes.isEmpty 
            ? const Center(child: Text('Nothing here!')) 
            : ListView.builder(
                itemCount: recipes.length,
                itemBuilder: (context, i) => _recipeCard(recipes[i]),
              ),
        ),
      ],
    );
  }

  Widget _categoryCard(String category) {
    final recipe = Recipe.samples.firstWhere((r) => r.category == category, orElse: () => Recipe.samples[0]);
    final count = category == 'All' ? Recipe.samples.length : Recipe.samples.where((r) => r.category == category).length;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = category),
      child: CategoryCard(category: category, imagePath: recipe.imageUrl, count: count, isSelected: _selectedCategory == category),
    );
  }

  Widget _recipeCard(Recipe recipe) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetail(recipe: recipe))).then((_) => setState(() {})),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Stack(children: [
              Hero(tag: recipe.label, child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset(recipe.imageUrl))),
              Positioned(top: 8, right: 8, child: CircleAvatar(
                backgroundColor: Theme.of(context).cardColor.withOpacity(0.7),
                child: IconButton(
                  icon: Icon(recipe.isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.red),
                  onPressed: () {
                    setState(() => recipe.isFavorite = !recipe.isFavorite);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(recipe.isFavorite ? 'Saved!' : 'Removed!'),
                      action: SnackBarAction(label: 'Undo', onPressed: () => setState(() => recipe.isFavorite = !recipe.isFavorite)),
                    ));
                  },
                ),
              )),
            ]),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(recipe.label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Chip(label: Text(recipe.category, style: const TextStyle(fontSize: 10))),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _buildRestaurantList() {
    final restaurants = [
      {'n': 'Green Garden', 'r': '4.5', 'd': '1.2 km'},
      {'n': 'Pasta Palace', 'r': '4.8', 'd': '2.5 km'},
      {'n': 'The Soup Bowl', 'r': '4.2', 'd': '0.8 km'},
    ];
    return ListView(children: restaurants.map((res) => Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        leading: const Icon(Icons.restaurant),
        title: Text(res['n']!),
        subtitle: Text(res['d']!),
        trailing: Text('⭐ ${res['r']}'),
      ),
    )).toList());
  }
}

class CategoryCard extends StatelessWidget {
  final String category, imagePath;
  final int count;
  final bool isSelected;

  const CategoryCard({super.key, required this.category, required this.imagePath, required this.count, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140, margin: const EdgeInsets.only(left: 16, bottom: 10),
      decoration: BoxDecoration(
        color: isSelected ? Colors.green.withOpacity(0.1) : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: isSelected ? Border.all(color: Colors.green, width: 2) : null,
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: Container(
          decoration: BoxDecoration(color: Colors.brown.shade300, borderRadius: const BorderRadius.vertical(top: Radius.circular(16))),
          child: Stack(children: [
            const Positioned(top: 8, left: 8, child: Text('Yummy', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
            Positioned(right: -10, top: 40, child: Transform.rotate(angle: math.pi/2, child: Text(category, style: TextStyle(color: Colors.black.withOpacity(0.2), fontSize: 20, fontWeight: FontWeight.bold)))),
            Center(child: CircleAvatar(radius: 35, backgroundColor: Colors.white, child: Padding(padding: const EdgeInsets.all(2), child: CircleAvatar(backgroundImage: AssetImage(imagePath))))),
          ]),
        )),
        Padding(padding: const EdgeInsets.all(8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(category, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('$count Recipes', style: const TextStyle(fontSize: 10)),
        ])),
      ]),
    );
  }
}

class RecipeSearchDelegate extends SearchDelegate {
  final List<Recipe> allRecipes;
  RecipeSearchDelegate({required this.allRecipes});

  @override
  List<Widget> buildActions(BuildContext ctx) => [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];
  @override
  Widget buildLeading(BuildContext ctx) => IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(ctx, null));
  @override
  Widget buildResults(BuildContext ctx) => _buildList(ctx);
  @override
  Widget buildSuggestions(BuildContext ctx) => _buildList(ctx);

  Widget _buildList(BuildContext ctx) {
    final list = allRecipes.where((r) => r.label.toLowerCase().contains(query.toLowerCase())).toList();
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, i) => ListTile(
        leading: Image.asset(list[i].imageUrl, width: 40),
        title: Text(list[i].label),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetail(recipe: list[i]))),
      ),
    );
  }
}
