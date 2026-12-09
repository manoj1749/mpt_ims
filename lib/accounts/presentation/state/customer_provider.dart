// ignore_for_file: cast_from_null_always_fails

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/accounts/data/models/customer.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/accounts/repository/customer_repository.dart';
import 'package:mpt_ims/core/utils/company_config.dart';

final customerBoxProvider = Provider<Box<Customer>>((ref) {
  throw UnimplementedError();
});

final customerListProvider =
    StateNotifierProvider<CustomerNotifier, List<Customer>>((ref) {
  return CustomerNotifier(ref.read(customerBoxProvider));
});

class CustomerNotifier extends BaseProvider<Customer> {
  CustomerNotifier(Box<Customer> box) : super(CustomerRepository(box));

  // Get customer by name
  Customer? getCustomerByName(String name) {
    return state.firstWhere(
      (customer) => customer.name == name,
      orElse: () => null as Customer,
    );
  }

  // Generate next sequential customer code
  String generateNextCustomerCode() {
    final customers = state;
    int maxNumber = 0;

    final prefix = '${companyCodePrefix}CM-';
    final altPrefix = companyCodePrefix == 'MPT' ? 'AICM-' : 'MPTCM-';

    for (var customer in customers) {
      final code = customer.customerCode;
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

  // Search customers with custom matcher
  List<Customer> searchCustomers(String query) {
    return search(query, (customer, query) {
      return customer.name.toLowerCase().contains(query) ||
          customer.address1.toLowerCase().contains(query) ||
          customer.address2.toLowerCase().contains(query) ||
          customer.address3.toLowerCase().contains(query) ||
          customer.address4.toLowerCase().contains(query) ||
          customer.contact.toLowerCase().contains(query) ||
          customer.phone.toLowerCase().contains(query) ||
          customer.email.toLowerCase().contains(query) ||
          customer.customerCode.toLowerCase().contains(query) ||
          customer.gstNo.toLowerCase().contains(query);
    });
  }
}
