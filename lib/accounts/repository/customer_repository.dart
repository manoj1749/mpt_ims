import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/accounts/data/models/customer.dart';

/// Customer records in Firestore collection 'customers'.
class CustomerRepository extends FirestoreRepository<Customer> {
  CustomerRepository(Box<Customer> box) : super(box, 'customers');

  @override
  Map<String, dynamic> toMap(Customer customer) {
    return {
      'name': customer.name,
      'customerCode': customer.customerCode,
      'address1': customer.address1,
      'address2': customer.address2,
      'address3': customer.address3,
      'address4': customer.address4,
      'state': customer.state,
      'stateCode': customer.stateCode,
      'pan': customer.pan,
      'gstNo': customer.gstNo,
      'igst': customer.igst,
      'cgst': customer.cgst,
      'sgst': customer.sgst,
      'totalGst': customer.totalGst,
      'contact': customer.contact,
      'phone': customer.phone,
      'email': customer.email,
      'email1': customer.email1,
      'bank': customer.bank,
      'branch': customer.branch,
      'account': customer.account,
      'ifsc': customer.ifsc,
      'paymentTerms': customer.paymentTerms,
      'attachments': customer.attachments,
    };
  }

  @override
  Customer fromMap(Map<String, dynamic> map) {
    return Customer(
      name: map['name'] ?? '',
      customerCode: map['customerCode'] ?? '',
      address1: map['address1'] ?? '',
      address2: map['address2'] ?? '',
      address3: map['address3'] ?? '',
      address4: map['address4'] ?? '',
      state: map['state'] ?? '',
      stateCode: map['stateCode'] ?? '',
      pan: map['pan'] ?? '',
      gstNo: map['gstNo'] ?? '',
      igst: map['igst'] ?? '',
      cgst: map['cgst'] ?? '',
      sgst: map['sgst'] ?? '',
      totalGst: map['totalGst'] ?? '',
      contact: map['contact'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      email1: map['email1'] ?? '',
      bank: map['bank'] ?? '',
      branch: map['branch'] ?? '',
      account: map['account'] ?? '',
      ifsc: map['ifsc'] ?? '',
      paymentTerms: map['paymentTerms'] ?? '',
      attachments: (map['attachments'] as List?)?.cast<String>() ?? const [],
    );
  }

  @override
  String idOf(Customer customer) => customer.customerCode;
}
