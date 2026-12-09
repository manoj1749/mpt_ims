import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/accounts/data/models/payment_terms.dart';

/// PaymentTerms records in Firestore collection 'paymentTerms'.
class PaymentTermsRepository extends FirestoreRepository<PaymentTerms> {
  PaymentTermsRepository(Box<PaymentTerms> box) : super(box, 'paymentTerms');

  @override
  Map<String, dynamic> toMap(PaymentTerms paymentTerms) {
    return {
      'name': paymentTerms.name,
    };
  }

  @override
  PaymentTerms fromMap(Map<String, dynamic> map) {
    return PaymentTerms(
      name: map['name'] ?? '',
    );
  }

  @override
  String idOf(PaymentTerms paymentTerms) => paymentTerms.name;
}
