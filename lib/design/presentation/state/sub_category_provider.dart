import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/design/data/models/sub_category.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/design/repository/sub_category_repository.dart';

final subCategoryBoxProvider = Provider<Box<SubCategory>>((ref) {
  throw UnimplementedError();
});

final subCategoryListProvider =
    StateNotifierProvider<SubCategoryNotifier, List<SubCategory>>(
  (ref) => SubCategoryNotifier(ref.read(subCategoryBoxProvider)),
);

class SubCategoryNotifier extends BaseProvider<SubCategory> {
  SubCategoryNotifier(Box<SubCategory> box) : super(SubCategoryRepository(box));

  // Map old method names to new base provider methods
  Future<void> loadSubCategories() => loadData();
  Future<void> addSubCategory(String name, String categoryName) =>
      add(SubCategory(name: name, categoryName: categoryName));
  Future<void> deleteSubCategory(SubCategory subCategory) =>
      delete(subCategory);

  // Helper methods
  List<SubCategory> getSubCategoriesForCategory(String categoryName) {
    return state
        .where((subCategory) => subCategory.categoryName == categoryName)
        .toList();
  }
}
