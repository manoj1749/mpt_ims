import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/accounts/data/models/payment_terms.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/accounts/repository/payment_terms_repository.dart';

final paymentTermsBoxProvider = Provider<Box<PaymentTerms>>((ref) {
  throw UnimplementedError();
});

final paymentTermsListProvider =
    StateNotifierProvider<PaymentTermsNotifier, List<PaymentTerms>>(
  (ref) => PaymentTermsNotifier(ref.read(paymentTermsBoxProvider)),
);

class PaymentTermsNotifier extends BaseProvider<PaymentTerms> {
  PaymentTermsNotifier(Box<PaymentTerms> box) : super(PaymentTermsRepository(box));

  // Map old method names to new base provider methods
  Future<void> loadPaymentTerms() => loadData();
  Future<void> addPaymentTerm(String name) => add(PaymentTerms(name: name));
  Future<void> updatePaymentTerm(PaymentTerms paymentTerms) => update(paymentTerms);
  Future<void> deletePaymentTerm(PaymentTerms paymentTerms) => delete(paymentTerms);

  // Helper methods
  PaymentTerms? getPaymentTermByName(String name) {
    try {
      return state.firstWhere((term) => term.name == name);
    } catch (_) {
      return null;
    }
  }
}
