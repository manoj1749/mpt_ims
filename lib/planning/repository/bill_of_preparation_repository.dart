import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/planning/data/models/bill_of_preparation.dart';

/// Bills of preparation in Firestore collection 'billOfPreparations', keyed by jobNo_createdDate.
class BillOfPreparationRepository extends FirestoreRepository<BillOfPreparation> {
  BillOfPreparationRepository(Box<BillOfPreparation> box) : super(box, 'billOfPreparations');

  @override
  BillOfPreparation fromMap(Map<String, dynamic> map) {
    final cktTypesList = (map['cktTypes'] as List<dynamic>?)
        ?.map((ckt) => CktType(
              name: ckt['name'] ?? '',
              quantity: (ckt['quantity'] ?? 0).toDouble(),
            ))
        .toList() ?? <CktType>[];
        
    final materialsList = (map['materials'] as List<dynamic>?)
        ?.map((mat) {
          final cktTypesList = (mat['cktTypes'] as List<dynamic>?)
              ?.map((ckt) => MaterialCktType(
                    cktTypeName: ckt['cktTypeName'] ?? '',
                    cktTypeQuantity: (ckt['cktTypeQuantity'] ?? 0).toDouble(),
                    materialQuantity: (ckt['materialQuantity'] ?? 0).toDouble(),
                  ))
              .toList() ?? <MaterialCktType>[];
          
          return BopMaterial(
            materialCode: mat['materialCode'] ?? '',
            materialDescription: mat['materialDescription'] ?? '',
            materialSource: mat['materialSource'] ?? 'material_master',
            cktTypes: cktTypesList,
          );
        })
        .toList() ?? <BopMaterial>[];

    return BillOfPreparation(
      jobNo: map['jobNo'] ?? '',
      createdDate: map['createdDate'] ?? '',
      cktTypes: cktTypesList,
      materials: materialsList,
      finalValue: (map['finalValue'] ?? 0).toDouble(),
    );
  }

  @override
  Map<String, dynamic> toMap(BillOfPreparation bop) {
    return {
      'jobNo': bop.jobNo,
      'createdDate': bop.createdDate,
      'cktTypes': bop.cktTypes.map((ckt) => {
        'name': ckt.name,
        'quantity': ckt.quantity,
      }).toList(),
      'materials': bop.materials.map((mat) => {
        'materialCode': mat.materialCode,
        'materialDescription': mat.materialDescription,
        'materialSource': mat.materialSource,
        'cktTypes': mat.cktTypes.map((ckt) => {
          'cktTypeName': ckt.cktTypeName,
          'cktTypeQuantity': ckt.cktTypeQuantity,
          'materialQuantity': ckt.materialQuantity,
        }).toList(),
      }).toList(),
      'finalValue': bop.finalValue,
    };
  }

  @override
  String idOf(BillOfPreparation bop) {
    return '${bop.jobNo}_${bop.createdDate}'; // Unique identifier
  }
}
