import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/design/data/models/inventory_classification.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/design/repository/inventory_classification_repository.dart';

final inventoryClassificationBoxProvider = Provider<Box<InventoryClassification>>((ref) {
  throw UnimplementedError();
});

final inventoryClassificationListProvider =
    StateNotifierProvider<InventoryClassificationNotifier, List<InventoryClassification>>(
  (ref) => InventoryClassificationNotifier(ref.read(inventoryClassificationBoxProvider)),
);

class InventoryClassificationNotifier extends BaseProvider<InventoryClassification> {
  InventoryClassificationNotifier(Box<InventoryClassification> box) : super(InventoryClassificationRepository(box));

  // Map old method names to new base provider methods
  Future<void> loadInventoryClassifications() => loadData();
  Future<void> addInventoryClassification(String name) => add(InventoryClassification(name: name));
  Future<void> updateInventoryClassification(InventoryClassification inventoryClassification) => update(inventoryClassification);
  Future<void> deleteInventoryClassification(InventoryClassification inventoryClassification) => delete(inventoryClassification);

  // Helper methods
  InventoryClassification? getInventoryClassificationByName(String name) {
    try {
      return state.firstWhere((inventoryClassification) => inventoryClassification.name == name);
    } catch (_) {
      return null;
    }
  }

  List<InventoryClassification> getInventoryClassificationsRequiringQC() {
    return state.where((inventoryClassification) => inventoryClassification.requiresQualityCheck).toList();
  }

  List<InventoryClassification> getInventoryClassificationsWithExpiry() {
    return state.where((inventoryClassification) => inventoryClassification.hasExpiryDate ?? false).toList();
  }

  List<InventoryClassification> getInventoryClassificationsWithShelfLife() {
    return state.where((inventoryClassification) => inventoryClassification.hasShelfLife ?? false).toList();
  }
}
