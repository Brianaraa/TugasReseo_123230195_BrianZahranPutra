import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal_model.dart';

class ApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  /// Ambil daftar resep berdasarkan kategori (untuk Home Page)
  /// Default kategori: Chicken
  static Future<List<Meal>> getMealsByCategory(String category) async {
    final url = Uri.parse('$_baseUrl/filter.php?c=$category');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List meals = data['meals'] ?? [];
      return meals.map((m) => Meal.fromFilterJson(m)).toList();
    } else {
      throw Exception('Gagal mengambil data resep');
    }
  }

  /// Ambil detail resep berdasarkan ID (untuk Detail Page)
  static Future<Meal> getMealById(String id) async {
    final url = Uri.parse('$_baseUrl/lookup.php?i=$id');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List meals = data['meals'] ?? [];
      if (meals.isEmpty) throw Exception('Resep tidak ditemukan');
      return Meal.fromDetailJson(meals[0]);
    } else {
      throw Exception('Gagal mengambil detail resep');
    }
  }
}
