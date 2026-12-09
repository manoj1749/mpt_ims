import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/design/data/models/category_parameter_mapping.dart';

class CategoryParameterMappingRepository extends FirestoreRepository<CategoryParameterMapping> {
  CategoryParameterMappingRepository(Box<CategoryParameterMapping> box) : super(box, 'category_parameter_mappings');

  @override
  String idOf(CategoryParameterMapping mapping) => mapping.category;

  @override
  Map<String, dynamic> toMap(CategoryParameterMapping mapping) {
    return {
      'category': mapping.category,
      'parameters': mapping.parameters,
      'requiresExpiryDate': mapping.requiresExpiryDate,
    };
  }

  @override
  CategoryParameterMapping fromMap(Map<String, dynamic> map) {
    return CategoryParameterMapping(
      category: map['category'] ?? '',
      parameters: List<String>.from(map['parameters'] ?? []),
      requiresExpiryDate: map['requiresExpiryDate'] ?? false,
    );
  }
}
