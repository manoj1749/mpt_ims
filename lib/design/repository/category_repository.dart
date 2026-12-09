import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/design/data/models/category.dart';

class CategoryRepository extends FirestoreRepository<Category> {
  CategoryRepository(Box<Category> box) : super(box, 'categories');

  @override
  String idOf(Category category) => category.name;

  @override
  Map<String, dynamic> toMap(Category category) {
    return {
      'name': category.name,
      'requiresQualityCheck': category.requiresQualityCheck,
      'sampleSizeLessThan100': category.sampleSizeLessThan100,
      'sampleSize100To500': category.sampleSize100To500,
      'sampleSizeGreaterThan500': category.sampleSizeGreaterThan500,
      'hasExpiryDate': category.hasExpiryDate,
      'hasShelfLife': category.hasShelfLife,
      'shelfLifeValue': category.shelfLifeValue,
      'shelfLifeUnit': category.shelfLifeUnit,
    };
  }

  @override
  Category fromMap(Map<String, dynamic> map) {
    return Category(
      name: map['name'] ?? '',
      requiresQualityCheck: map['requiresQualityCheck'] ?? true,
      sampleSizeLessThan100: map['sampleSizeLessThan100'],
      sampleSize100To500: map['sampleSize100To500'],
      sampleSizeGreaterThan500: map['sampleSizeGreaterThan500'],
      hasExpiryDate: map['hasExpiryDate'],
      hasShelfLife: map['hasShelfLife'],
      shelfLifeValue: map['shelfLifeValue'],
      shelfLifeUnit: map['shelfLifeUnit'],
    );
  }
}
