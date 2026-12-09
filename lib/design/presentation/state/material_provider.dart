import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/design/data/models/material_item.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/design/repository/material_item_repository.dart';

final materialBoxProvider = Provider<Box<MaterialItem>>((ref) {
  throw UnimplementedError();
});

final materialListProvider =
    StateNotifierProvider<MaterialNotifier, List<MaterialItem>>(
  (ref) => MaterialNotifier(ref.read(materialBoxProvider)),
);

class MaterialNotifier extends BaseProvider<MaterialItem> {
  MaterialNotifier(Box<MaterialItem> box) : super(MaterialItemRepository(box));

  String _normalizeKey(String value) => value.trim().toUpperCase();

  void _validateUniquePartNoAndDescription(MaterialItem material,
      {String? existingMaterialId}) {
    final partNoKey = _normalizeKey(material.partNo);
    final descriptionKey = _normalizeKey(material.description);

    for (final m in state) {
      final id = getModelId(m);
      if (existingMaterialId != null && id == existingMaterialId) {
        continue;
      }

      if (_normalizeKey(m.partNo) == partNoKey) {
        throw Exception('Part number already exists');
      }
      if (_normalizeKey(m.description) == descriptionKey) {
        throw Exception('Description already exists');
      }
    }
  }

  // Map old method names to new base provider methods
  Future<void> loadMaterials() => loadData();
  Future<void> addMaterial(MaterialItem material) {
    _validateUniquePartNoAndDescription(material);
    return add(material);
  }
  Future<void> updateMaterial(int index, MaterialItem material) async {
    final existingMaterial = box.getAt(index);
    if (existingMaterial != null) {
      _validateUniquePartNoAndDescription(
        material,
        existingMaterialId: getModelId(existingMaterial),
      );
      await update(material);
    }
  }

  Future<void> deleteMaterial(MaterialItem material) => delete(material);

  // Helper methods
  List<MaterialItem> getMaterialsByCategory(String category) {
    return state.where((material) => material.category == category).toList();
  }

  List<MaterialItem> getMaterialsBySubCategory(String subCategory) {
    return state
        .where((material) => material.subCategory == subCategory)
        .toList();
  }

  MaterialItem? getMaterialBySlNo(String slNo) {
    try {
      return state.firstWhere((material) => material.slNo == slNo);
    } catch (_) {
      return null;
    }
  }

  List<MaterialItem> searchMaterials(String query) {
    final lowercaseQuery = query.toLowerCase();
    return state
        .where((material) =>
            material.description.toLowerCase().contains(lowercaseQuery) ||
            material.partNo.toLowerCase().contains(lowercaseQuery) ||
            material.category.toLowerCase().contains(lowercaseQuery) ||
            material.subCategory.toLowerCase().contains(lowercaseQuery))
        .toList();
  }

  // One-time migration: ensure inventoryClassification is present in Firestore for all items
  Future<void> migrateEnsureInventoryClassificationField() async {
    for (final material in state) {
      // Ensure non-null string
      material.inventoryClassification = material.inventoryClassification ?? '';
      await update(material);
    }
    await refresh();
  }
}
