import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/category_model.dart';
import '../models/question_model.dart';

class ApiService {
  static const String _categoryUrl = "https://opentdb.com/api_category.php";

  /// True when the last fetch returned the built-in fallback categories.
  static bool lastFetchUsedFallback = false;

  Future<List<Category>> fetchCategories() async {
    lastFetchUsedFallback = false;

    try {
      final response = await http
          .get(Uri.parse(_categoryUrl))
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List categoriesJson = data['trivia_categories'];
        return categoriesJson.map((e) => Category.fromJson(e)).toList();
      }
      // Non-200 -> fallback
      return _fallbackCategories();
    } on SocketException catch (_) {
      return _fallbackCategories();
    } on HttpException catch (_) {
      return _fallbackCategories();
    } on FormatException catch (_) {
      return _fallbackCategories();
    } catch (_) {
      return _fallbackCategories();
    }
  }

  List<Category> _fallbackCategories() {
    lastFetchUsedFallback = true;
    return [
      Category(id: 9, name: 'General Knowledge'),
      Category(id: 17, name: 'Science & Nature'),
      Category(id: 23, name: 'History'),
      Category(id: 21, name: 'Sports'),
      Category(id: 22, name: 'Geography'),
      Category(id: 12, name: 'Music'),
    ];
  }


 // Fetch questions from OpenTDB
  Future<List<Question>> fetchQuestions({
    required int amount,
    required int categoryId,
    required String difficulty,
    required String type,
  }) async {
    String url =
        "https://opentdb.com/api.php?amount=$amount&category=$categoryId";
    if (difficulty != 'Any') url += "&difficulty=${difficulty.toLowerCase()}";
    url += "&type=${type.toLowerCase()}";

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List results = data['results'];
      return results.map((e) => Question.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load questions");
    }
  }
}
