import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal_model.dart';
import 'meal_page.dart';
import 'detail_page.dart';

class CategoryPage extends StatefulWidget {
  @override
  _CategoryPageState createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final ApiService _apiService = ApiService();
  late Future<List<dynamic>> _categories;

  TextEditingController _searchController = TextEditingController();
  List<Meal> _searchResults = [];
  bool _isSearching = false;
  bool _isLoadingSearch = false;

  @override
  void initState() {
    super.initState();
    _categories = _apiService.fetchCategories();
  }
  void _onSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _isLoadingSearch = true;
      _isSearching = true;
    });

    try {
      final results = await _apiService.searchMeals(query);
      setState(() {
        _searchResults = results;
        _isLoadingSearch = false;
      });
    } catch (e) {
      setState(() => _isLoadingSearch = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pencarian gagal: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Resep Masakan'),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => _onSearch(value),
              decoration: InputDecoration(
                hintText: 'Cari masakan...',
                fillColor: Colors.white,
                filled: true,
                prefixIcon: Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                    icon: Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      _onSearch("");
                    })
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
              ),
            ),
          ),
        ),
      ),
      body: _isSearching
          ? _buildSearchResultsList()
          : _buildCategoryGrid(),
    );
  }
  Widget _buildSearchResultsList() {
    if (_isLoadingSearch) return Center(child: CircularProgressIndicator());

    if (_searchResults.isEmpty) {
      return Center(child: Text('Masakan "${_searchController.text}" tidak ditemukan.'));
    }

    return ListView.builder(
      padding: EdgeInsets.all(10),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final meal = _searchResults[index];
        return Card(
          margin: EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(meal.strMealThumb!, width: 60, height: 60, fit: BoxFit.cover),
            ),
            title: Text(meal.strMeal!, style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(meal.strCategory ?? ""),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => DetailPage(mealId: meal.idMeal!))
              );
            },
          ),
        );
      },
    );
  }
  Widget _buildCategoryGrid() {
    return FutureBuilder<List<dynamic>>(
      future: _categories,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasData) {
          return GridView.builder(
            padding: EdgeInsets.all(10),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.9,
            ),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              var category = snapshot.data![index];
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => MealPage(categoryName: category['strCategory'])),
                  );
                },
                child: Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Image.network(category['strCategoryThumb']),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                            category['strCategory'],
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }
        return Center(child: Text('Gagal memuat kategori'));
      },
    );
  }
}