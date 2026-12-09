import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/design/data/models/customer_scope_material_issue_master.dart';

class CustomerScopeMaterialIssueMasterRepository extends FirestoreRepository<CustomerScopeMaterialIssueMaster> {
  CustomerScopeMaterialIssueMasterRepository(Box<CustomerScopeMaterialIssueMaster> box) : super(box, 'customer_scope_material_issue_masters');

  @override
  String idOf(CustomerScopeMaterialIssueMaster material) => material.partNo;

  @override
  Map<String, dynamic> toMap(CustomerScopeMaterialIssueMaster material) {
    return {
      'slNo': material.slNo,
      'description': material.description,
      'partNo': material.partNo,
      'unit': material.unit,
      'category': material.category,
      'subCategory': material.subCategory,
      'storageLocation': material.storageLocation,
      'rackNumber': material.rackNumber,
      'binNumber': material.binNumber,
      'hsnCode': material.hsnCode,
      'actualWeight': material.actualWeight,
      'inventoryClassification': material.inventoryClassification,
    };
  }

  @override
  CustomerScopeMaterialIssueMaster fromMap(Map<String, dynamic> map) {
    return CustomerScopeMaterialIssueMaster(
      slNo: map['slNo'] ?? '',
      description: map['description'] ?? '',
      partNo: map['partNo'] ?? '',
      unit: map['unit'] ?? '',
      category: map['category'] ?? '',
      subCategory: map['subCategory'] ?? '',
      storageLocation: map['storageLocation'],
      rackNumber: map['rackNumber'],
      binNumber: map['binNumber'],
      hsnCode: map['hsnCode'],
      actualWeight: map['actualWeight'],
      inventoryClassification: map['inventoryClassification'] ?? '',
    );
  }
}
