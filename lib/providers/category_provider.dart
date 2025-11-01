import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/api_service.dart';

class CategoryProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Category> _categories = [];
  bool _loading = false;
  String? _error;
  String? _warning;

  List<Category> get categories => _categories;
  bool get loading => _loading;
  String? get error => _error;
  String? get warning => _warning;

  Future<void> fetchCategories() async {
    if (_categories.isNotEmpty) return; // cache for session
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _categories = await _apiService.fetchCategories();
      // If the service used a fallback (network error), surface a non-fatal
      // warning so the UI can show that these are offline categories.
      _warning = ApiService.lastFetchUsedFallback
          ? 'Offline: showing bundled categories'
          : null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
