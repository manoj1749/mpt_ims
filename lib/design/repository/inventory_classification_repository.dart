import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/design/data/models/inventory_classification.dart';

class InventoryClassificationRepository extends FirestoreRepository<InventoryClassification> {
  InventoryClassificationRepository(Box<InventoryClassification> box) : super(box, 'inventory_classifications');

  @override
  String idOf(InventoryClassification inventoryClassification) => inventoryClassification.name;

  @override
  Map<String, dynamic> toMap(InventoryClassification inventoryClassification) {
    return {
      'name': inventoryClassification.name,
      'requiresQualityCheck': inventoryClassification.requiresQualityCheck,
      'sampleSizeLessThan100': inventoryClassification.sampleSizeLessThan100,
      'sampleSize100To500': inventoryClassification.sampleSize100To500,
      'sampleSizeGreaterThan500': inventoryClassification.sampleSizeGreaterThan500,
      'hasExpiryDate': inventoryClassification.hasExpiryDate,
      'hasShelfLife': inventoryClassification.hasShelfLife,
      'shelfLifeValue': inventoryClassification.shelfLifeValue,
      'shelfLifeUnit': inventoryClassification.shelfLifeUnit,
    };
  }

  @override
  InventoryClassification fromMap(Map<String, dynamic> map) {
    return InventoryClassification(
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
