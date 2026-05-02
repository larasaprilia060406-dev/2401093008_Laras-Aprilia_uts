import 'dart:convert';

class MealModel {
  List<Meal>? meals;

  MealModel({this.meals});

  factory MealModel.fromJson(Map<String, dynamic> json) {
    return MealModel(
      meals: json['meals'] != null
          ? (json['meals'] as List).map((i) => Meal.fromJson(i)).toList()
          : null,
    );
  }
}

class Meal {
  String? idMeal;
  String? strMeal;
  String? strMealThumb;
  String? strInstructions;
  String? strCategory;
  String? strArea;
  List<String>? ingredients;

  Meal({
    this.idMeal, this.strMeal, this.strMealThumb,
    this.strInstructions, this.strCategory, this.strArea, this.ingredients
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    List<String> tempIngredients = [];
    for (int i = 1; i <= 20; i++) {
      String? ingredient = json['strIngredient$i'];
      String? measure = json['strMeasure$i'];
      if (ingredient != null && ingredient.trim().isNotEmpty) {
        tempIngredients.add("$ingredient - $measure");
      }
    }

    return Meal(
      idMeal: json['idMeal'],
      strMeal: json['strMeal'],
      strMealThumb: json['strMealThumb'],
      strInstructions: json['strInstructions'],
      strCategory: json['strCategory'],
      strArea: json['strArea'],
      ingredients: tempIngredients,
    );
  }
}