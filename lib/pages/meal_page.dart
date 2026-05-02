import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal_model.dart';
import 'detail_page.dart';

class MealPage extends StatelessWidget {
  final String categoryName;
  final ApiService _apiService = ApiService();

  MealPage({required this.categoryName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$categoryName Meals')),
      body: FutureBuilder<List<Meal>>(
        future: _apiService.fetchMealsByCategory(categoryName),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan'));
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                var meal = snapshot.data![index];
                return ListTile(
                  leading: Image.network(meal.strMealThumb!),
                  title: Text(meal.strMeal!),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(mealId: meal.idMeal!),
                      ),
                    );
                  },
                );
              },
            );
          }
        },
      ),
    );
  }
}