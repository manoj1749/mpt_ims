import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/accounts/data/models/supplier.dart';

/// Supplier records in Firestore collection 'suppliers'.
class SupplierRepository extends FirestoreRepository<Supplier> {
  SupplierRepository(super.box, [super.collectionName = 'suppliers']);

  @override
  Map<String, dynamic> toMap(Supplier supplier) {
    return {
      'name': supplier.name,
      'contact': supplier.contact,
      'phone': supplier.phone,
      'email': supplier.email,
      'vendorCode': supplier.vendorCode,
      'address1': supplier.address1,
      'address2': supplier.address2,
      'address3': supplier.address3,
      'address4': supplier.address4,
      'state': supplier.state,
      'stateCode': supplier.stateCode,
      'paymentTerms': supplier.paymentTerms,
      'pan': supplier.pan,
      'gstNo': supplier.gstNo,
      'igst': supplier.igst,
      'cgst': supplier.cgst,
      'sgst': supplier.sgst,
      'totalGst': supplier.totalGst,
      'bank': supplier.bank,
      'branch': supplier.branch,
      'account': supplier.account,
      'ifsc': supplier.ifsc,
      'email1': supplier.email1,
      'attachments': supplier.attachments,
    };
  }

  @override
  Supplier fromMap(Map<String, dynamic> map) {
    return Supplier(
      name: map['name'] ?? '',
      contact: map['contact'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      vendorCode: map['vendorCode'] ?? '',
      address1: map['address1'] ?? '',
      address2: map['address2'] ?? '',
      address3: map['address3'] ?? '',
      address4: map['address4'] ?? '',
      state: map['state'] ?? '',
      stateCode: map['stateCode'] ?? '',
      paymentTerms: map['paymentTerms'] ?? '',
      pan: map['pan'] ?? '',
      gstNo: map['gstNo'] ?? '',
      igst: map['igst'] ?? '',
      cgst: map['cgst'] ?? '',
      sgst: map['sgst'] ?? '',
      totalGst: map['totalGst'] ?? '',
      bank: map['bank'] ?? '',
      branch: map['branch'] ?? '',
      account: map['account'] ?? '',
      ifsc: map['ifsc'] ?? '',
      email1: map['email1'] ?? '',
      attachments: (map['attachments'] as List?)?.cast<String>() ?? const [],
    );
  }

  @override
  String idOf(Supplier supplier) => supplier.vendorCode;
}
