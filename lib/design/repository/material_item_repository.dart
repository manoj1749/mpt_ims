import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/design/data/models/material_item.dart';
import 'package:mpt_ims/design/data/models/vendor_material_rate.dart';

class MaterialItemRepository extends FirestoreRepository<MaterialItem> {
  MaterialItemRepository(Box<MaterialItem> box) : super(box, 'materials');

  @override
  String idOf(MaterialItem material) => material.partNo;

  @override
  Map<String, dynamic> toMap(MaterialItem material) {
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
      'saleRate': material.saleRate,
      'vendorRates': material.vendorRates
          .map((rate) => {
                'vendorId': rate.vendorId,
                'baseRate': rate.baseRate,
                'purchaseRate': rate.purchaseRate,
                'lastPurchaseDate': rate.lastPurchaseDate,
                'remarks': rate.remarks,
                'isPreferred': rate.isPreferred,
              })
          .toList(),
      'specifications': material.specifications,
      'rawMaterial': material.rawMaterial,
      'isPlatingRequired': material.isPlatingRequired,
    };
  }

  @override
  MaterialItem fromMap(Map<String, dynamic> map) {
    final vendorRatesList = (map['vendorRates'] as List<dynamic>?)
            ?.map((rateMap) => VendorMaterialRate(
                  vendorId: rateMap['vendorId'] ?? '',
                  baseRate: rateMap['baseRate'] ?? '',
                  purchaseRate: rateMap['purchaseRate'] ?? '',
                  lastPurchaseDate: rateMap['lastPurchaseDate'] ?? '',
                  remarks: rateMap['remarks'] ?? '',
                  isPreferred: rateMap['isPreferred'] ?? false,
                ))
            .toList() ??
        <VendorMaterialRate>[];

    return MaterialItem(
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
      saleRate: map['saleRate'] ?? '0',
      vendorRates: vendorRatesList,
      specifications: map['specifications'] != null
          ? Map<String, String>.from(map['specifications'] as Map)
          : null,
      rawMaterial: map['rawMaterial'] ?? '',
      isPlatingRequired: map['isPlatingRequired'] ?? false,
    );
  }
}
