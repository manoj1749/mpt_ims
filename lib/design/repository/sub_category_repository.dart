import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/design/data/models/sub_category.dart';

class SubCategoryRepository extends FirestoreRepository<SubCategory> {
  SubCategoryRepository(Box<SubCategory> box) : super(box, 'subCategories');

  @override
  String idOf(SubCategory subCategory) =>
      '${subCategory.categoryName}_${subCategory.name}';

  @override
  Map<String, dynamic> toMap(SubCategory subCategory) {
    return {
      'name': subCategory.name,
      'categoryName': subCategory.categoryName,
    };
  }

  @override
  SubCategory fromMap(Map<String, dynamic> map) {
    return SubCategory(
      name: map['name'] ?? '',
      categoryName: map['categoryName'] ?? '',
    );
  }
}
