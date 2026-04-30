import 'dart:convert';
import 'package:http/http.dart' as http;

class YogaApiService {
  static const String _baseUrl = 'https://yoga-api-nzy4.onrender.com/v1';

  Future<List<dynamic>> getAllCategories() async {
    final response = await http.get(Uri.parse('$_baseUrl/categories'));
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load categories');
    }
  }

  Future<Map<String, dynamic>> getCategoryById(int id, {String level = 'beginner'}) async {
    final response = await http.get(Uri.parse('$_baseUrl/categories?id=$id&level=$level'));
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load category details');
    }
  }

  Future<Map<String, dynamic>> getPoseById(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/poses?id=$id'));
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load pose details');
    }
  }
}
