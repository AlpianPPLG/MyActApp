import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category_model.dart';
import '../services/category_service.dart';

final categoryServiceProvider = Provider((ref) => CategoryService());

class CategoryState {
  final bool isLoading;
  final List<CategoryModel> categories;
  final String? error;

  CategoryState({
    this.isLoading = false,
    this.categories = const [],
    this.error,
  });

  CategoryState copyWith({
    bool? isLoading,
    List<CategoryModel>? categories,
    String? error,
  }) {
    return CategoryState(
      isLoading: isLoading ?? this.isLoading,
      categories: categories ?? this.categories,
      error: error,
    );
  }
}

class CategoryNotifier extends StateNotifier<CategoryState> {
  final CategoryService _categoryService;

  CategoryNotifier(this._categoryService) : super(CategoryState()) {
    loadCategories();
  }

  Future<void> loadCategories() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final categories = await _categoryService.getAllCategories();
      state = state.copyWith(
        isLoading: false,
        categories: categories,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> createCategory({
    required String name,
    String? icon,
    String? color,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _categoryService.createCategory(
        name: name,
        icon: icon,
        color: color,
      );
      await loadCategories();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> updateCategory({
    required int id,
    required String name,
    String? icon,
    String? color,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _categoryService.updateCategory(
        id: id,
        name: name,
        icon: icon,
        color: color,
      );
      await loadCategories();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> deleteCategory(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _categoryService.deleteCategory(id);
      await loadCategories();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }
}

final categoryProvider = StateNotifierProvider<CategoryNotifier, CategoryState>((ref) {
  return CategoryNotifier(ref.read(categoryServiceProvider));
});
