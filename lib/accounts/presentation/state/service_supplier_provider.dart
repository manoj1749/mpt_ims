import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/accounts/data/models/supplier.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/accounts/repository/service_supplier_repository.dart';
import 'package:mpt_ims/core/utils/company_config.dart';

final serviceSupplierBoxProvider = Provider<Box<Supplier>>((ref) {
  throw UnimplementedError();
});

final serviceSupplierListProvider =
    StateNotifierProvider<ServiceSupplierNotifier, List<Supplier>>(
  (ref) => ServiceSupplierNotifier(ref.read(serviceSupplierBoxProvider)),
);

class ServiceSupplierNotifier extends BaseProvider<Supplier> {
  ServiceSupplierNotifier(Box<Supplier> box) : super(ServiceSupplierRepository(box));

  Future<void> loadServiceSuppliers() => loadData();
  Future<void> addServiceSupplier(Supplier supplier) => add(supplier);
  Future<void> updateServiceSupplier(int key, Supplier supplier) async {
    await update(supplier);
  }

  Future<void> deleteServiceSupplier(Supplier supplier) => delete(supplier);

  String generateNextServiceSupplierCode() {
    final suppliers = state;
    int maxNumber = 0;

    final prefix = '${companyCodePrefix}SB-';
    final altPrefix = companyCodePrefix == 'MPT' ? 'AISB-' : 'MPTSB-';

    for (var supplier in suppliers) {
      final code = supplier.vendorCode;
      if ((code.startsWith(prefix) ||
              code.startsWith(altPrefix) ||
              code.startsWith('SVS-')) &&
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

  Supplier? getServiceSupplierByCode(String code) {
    try {
      return state.firstWhere((supplier) => supplier.vendorCode == code);
    } catch (_) {
      return null;
    }
  }

  List<Supplier> searchServiceSuppliers(String query) {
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
