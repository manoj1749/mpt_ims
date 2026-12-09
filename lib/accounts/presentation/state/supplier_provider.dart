import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/accounts/data/models/supplier.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/accounts/repository/supplier_repository.dart';
import 'package:mpt_ims/core/utils/company_config.dart';

final supplierBoxProvider = Provider<Box<Supplier>>((ref) {
  throw UnimplementedError();
});

final supplierListProvider =
    StateNotifierProvider<SupplierNotifier, List<Supplier>>(
  (ref) => SupplierNotifier(ref.read(supplierBoxProvider)),
);

class SupplierNotifier extends BaseProvider<Supplier> {
  SupplierNotifier(Box<Supplier> box) : super(SupplierRepository(box));

  // Map old method names to new base provider methods
  Future<void> loadSuppliers() => loadData();
  Future<void> addSupplier(Supplier supplier) => add(supplier);
  Future<void> updateSupplier(int key, Supplier supplier) async {
    // Use the base provider's update method which uses the unique identifier
    // This is more reliable than index-based lookup which can become stale
    await update(supplier);
  }

  Future<void> deleteSupplier(Supplier supplier) => delete(supplier);

  // Generate next sequential supplier code
  String generateNextSupplierCode() {
    final suppliers = state;
    int maxNumber = 0;

    final prefix = '${companyCodePrefix}SM-';
    final altPrefix = companyCodePrefix == 'MPT' ? 'AISM-' : 'MPTSM-';

    for (var supplier in suppliers) {
      final code = supplier.vendorCode;
      if ((code.startsWith(prefix) || code.startsWith(altPrefix)) &&
          code.contains('-')) {
        final numberPart = code.substring(code.lastIndexOf('-') + 1);
        final number = int.tryParse(numberPart);
        if (number != null && number > maxNumber) {
          maxNumber = number;
        }
      }
    }

    final nextNumber = maxNumber + 1;
    return '$prefix${nextNumber.toString().padLeft(5, '0')}';
  }

  // Helper methods
  Supplier? getSupplierByCode(String code) {
    try {
      return state.firstWhere((supplier) => supplier.vendorCode == code);
    } catch (_) {
      return null;
    }
  }

  List<Supplier> searchSuppliers(String query) {
    final lowercaseQuery = query.toLowerCase();
    return state
        .where((supplier) =>
            supplier.name.toLowerCase().contains(lowercaseQuery) ||
            supplier.vendorCode.toLowerCase().contains(lowercaseQuery) ||
            supplier.contact.toLowerCase().contains(lowercaseQuery) ||
            supplier.phone.toLowerCase().contains(lowercaseQuery) ||
            supplier.email.toLowerCase().contains(lowercaseQuery))
        .toList();
  }
}
