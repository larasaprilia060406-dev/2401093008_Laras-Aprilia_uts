import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/meal_model.dart';

class ApiService {
  static const String baseUrl = "https://www.themealdb.com/api/json/v1/1";

  Future<List<dynamic>> fetchCategories() async {
    final response = await http.get(Uri.parse("$baseUrl/categories.php"));
    if (response.statusCode == 200) return json.decode(response.body)['categories'];
    throw Exception('Gagal memuat kategori');
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final response = await http.get(Uri.parse("$baseUrl/filter.php?c=$category"));
    if (response.statusCode == 200) return MealModel.fromJson(json.decode(response.body)).meals ?? [];
    throw Exception('Gagal memuat masakan');
  }

  Future<Meal> fetchMealDetail(String id) async {
    final response = await http.get(Uri.parse("$baseUrl/lookup.php?i=$id"));
    if (response.statusCode == 200) return MealModel.fromJson(json.decode(response.body)).meals![0];
    throw Exception('Gagal memuat detail');
  }

  Future<List<Meal>> searchMeals(String query) async {
    final response = await http.get(Uri.parse("$baseUrl/search.php?s=$query"));
    if (response.statusCode == 200) return MealModel.fromJson(json.decode(response.body)).meals ?? [];
    throw Exception('Pencarian gagal');
  }
}