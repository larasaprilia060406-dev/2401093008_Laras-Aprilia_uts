import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal_model.dart';

class DetailPage extends StatelessWidget {
  final String mealId;
  final ApiService _apiService = ApiService();

  DetailPage({super.key, required this.mealId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Masakan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<Meal>(
        future: _apiService.fetchMealDetail(mealId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Gagal memuat detail resep.'));
          }

          final meal = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(meal.strMealThumb!),
                ),
                const SizedBox(height: 15),
                Text(
                    meal.strMeal!,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)
                ),
                const SizedBox(height: 8),
                Text(
                  "Category: ${meal.strCategory} | Area: ${meal.strArea}",
                  style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                ),
                const Divider(height: 30),
                const Text(
                    "Ingredients:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                ),
                const SizedBox(height: 10),
                ...meal.ingredients!.map((i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text("• $i"),
                )).toList(),
                const Divider(height: 30),
                const Text(
                    "Instructions:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                ),
                const SizedBox(height: 10),
                Text(
                  meal.strInstructions!,
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.chevron_left),
                    label: const Text("Kembali ke Daftar"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}