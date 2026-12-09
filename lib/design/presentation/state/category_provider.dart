import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/design/data/models/category.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/design/repository/category_repository.dart';

final categoryBoxProvider = Provider<Box<Category>>((ref) {
  throw UnimplementedError();
});

final categoryListProvider =
    StateNotifierProvider<CategoryNotifier, List<Category>>(
  (ref) => CategoryNotifier(ref.read(categoryBoxProvider)),
);

class CategoryNotifier extends BaseProvider<Category> {
  CategoryNotifier(Box<Category> box) : super(CategoryRepository(box));

  // Map old method names to new base provider methods
  Future<void> loadCategories() => loadData();
  Future<void> addCategory(String name) => add(Category(name: name));
  Future<void> updateCategory(Category category) => update(category);
  Future<void> deleteCategory(Category category) => delete(category);

  // Helper methods
  Category? getCategoryByName(String name) {
    try {
      return state.firstWhere((category) => category.name == name);
    } catch (_) {
      return null;
    }
  }

  List<Category> getCategoriesRequiringQC() {
    return state.where((category) => category.requiresQualityCheck).toList();
  }

  List<Category> getCategoriesWithExpiry() {
    return state.where((category) => category.hasExpiryDate ?? false).toList();
  }

  List<Category> getCategoriesWithShelfLife() {
    return state.where((category) => category.hasShelfLife ?? false).toList();
  }
}
