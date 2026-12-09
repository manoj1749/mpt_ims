import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/design/data/models/customer_scope_material_issue_master.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/design/repository/customer_scope_material_issue_master_repository.dart';

final customerScopeMaterialIssueMasterBoxProvider = Provider<Box<CustomerScopeMaterialIssueMaster>>((ref) {
  return Hive.box<CustomerScopeMaterialIssueMaster>('customer_scope_material_issue_masters');
});

final customerScopeMaterialIssueMasterListProvider =
    StateNotifierProvider<CustomerScopeMaterialIssueMasterNotifier, List<CustomerScopeMaterialIssueMaster>>(
  (ref) => CustomerScopeMaterialIssueMasterNotifier(ref.read(customerScopeMaterialIssueMasterBoxProvider)),
);

class CustomerScopeMaterialIssueMasterNotifier extends BaseProvider<CustomerScopeMaterialIssueMaster> {
  CustomerScopeMaterialIssueMasterNotifier(Box<CustomerScopeMaterialIssueMaster> box) : super(CustomerScopeMaterialIssueMasterRepository(box));

  // Map old method names to new base provider methods
  Future<void> loadCustomerScopeMaterialIssueMasters() => loadData();
  Future<void> addCustomerScopeMaterialIssueMaster(CustomerScopeMaterialIssueMaster material) => add(material);
  Future<void> updateCustomerScopeMaterialIssueMaster(int index, CustomerScopeMaterialIssueMaster material) async {
    final existingMaterial = box.getAt(index);
    if (existingMaterial != null) {
      await update(material);
    }
  }

  Future<void> deleteCustomerScopeMaterialIssueMaster(CustomerScopeMaterialIssueMaster material) => delete(material);

  // Helper methods
  List<CustomerScopeMaterialIssueMaster> getCustomerScopeMaterialIssueMastersByCategory(String category) {
    return state.where((material) => material.category == category).toList();
  }

  List<CustomerScopeMaterialIssueMaster> getCustomerScopeMaterialIssueMastersBySubCategory(String subCategory) {
    return state
        .where((material) => material.subCategory == subCategory)
        .toList();
  }

  CustomerScopeMaterialIssueMaster? getCustomerScopeMaterialIssueMasterBySlNo(String slNo) {
    try {
      return state.firstWhere((material) => material.slNo == slNo);
    } catch (_) {
      return null;
    }
  }

  List<CustomerScopeMaterialIssueMaster> searchCustomerScopeMaterialIssueMasters(String query) {
    final lowercaseQuery = query.toLowerCase();
    return state
        .where((material) =>
            material.description.toLowerCase().contains(lowercaseQuery) ||
            material.partNo.toLowerCase().contains(lowercaseQuery) ||
            material.category.toLowerCase().contains(lowercaseQuery) ||
            material.subCategory.toLowerCase().contains(lowercaseQuery))
        .toList();
  }
}
