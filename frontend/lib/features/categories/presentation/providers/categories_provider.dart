import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../data/models/category_model.dart';

class CategoriesState {
  final List<CategoryModel> categories;
  final bool isLoading;
  final String? errorMessage;

  const CategoriesState({
    this.categories = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  List<CategoryModel> get incomeCategories => categories.where((c) => c.type == 'income').toList();
  List<CategoryModel> get expenseCategories => categories.where((c) => c.type == 'expense').toList();

  CategoriesState copyWith({
    List<CategoryModel>? categories,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CategoriesState(
      categories: categories ?? this.categories,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class CategoriesNotifier extends StateNotifier<CategoriesState> {
  final ApiClient _apiClient = ApiClient();

  CategoriesNotifier() : super(const CategoriesState()) {
    loadCategories();
  }

  Future<void> loadCategories({String? type}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final query = type != null ? '?type=$type' : '';
      final response = await _apiClient.dio.get('/v1/categories$query');

      if (response.statusCode == 200 && response.data['success'] == true) {
        final rawList = response.data['data'] as List? ?? [];
        final list = rawList.map((e) => CategoryModel.fromJson(e)).toList();
        state = state.copyWith(categories: list, isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: ApiClient.extractErrorMessage(e),
      );
    }
  }

  Future<CategoryModel?> addCategory({
    required String name,
    required String type,
    String icon = 'folder',
    String color = '#2563EB',
  }) async {
    try {
      final response = await _apiClient.dio.post('/v1/categories', data: {
        'name': name.trim(),
        'type': type,
        'icon': icon,
        'color': color,
      });

      if (response.statusCode == 201 && response.data['success'] == true) {
        final newCategory = CategoryModel.fromJson(response.data['data']);
        state = state.copyWith(categories: [...state.categories, newCategory]);
        return newCategory;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> deleteCategory(int id) async {
    try {
      final response = await _apiClient.dio.delete('/v1/categories/$id');
      if (response.statusCode == 200) {
        state = state.copyWith(
          categories: state.categories.where((c) => c.id != id).toList(),
        );
        return true;
      }
    } catch (_) {}
    return false;
  }
}

final categoriesProvider = StateNotifierProvider<CategoriesNotifier, CategoriesState>((ref) {
  return CategoriesNotifier();
});
