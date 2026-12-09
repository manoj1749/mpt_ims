// ignore_for_file: avoid_print

import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/quality/data/models/quality_inspection.dart';

class QualityInspectionRepository extends FirestoreRepository<QualityInspection> {
  QualityInspectionRepository(Box<QualityInspection> box) : super(box, 'qualityInspections');

  @override
  String idOf(QualityInspection inspection) => inspection.inspectionNo;

  @override
  Map<String, dynamic> toMap(QualityInspection inspection) {
    return {
      'inspectionNo': inspection.inspectionNo,
      'inspectionDate': inspection.inspectionDate,
      'grnNo': inspection.grnNo,
      'supplierName': inspection.supplierName,
      'poNo': inspection.poNo,
      'billNo': inspection.billNo,
      'billDate': inspection.billDate,
      'receivedDate': inspection.receivedDate,
      'grnDate': inspection.grnDate,
      'inspectedBy': inspection.inspectedBy,
      'approvedBy': inspection.approvedBy,
      'status': inspection.status,
      'parameterValidationTimestamp': inspection.parameterValidationTimestamp,
      'prNumbers': inspection.prNumbers,
      'jobNumbers': inspection.jobNumbers,
      'capaNo': inspection.capaNo,
      'capaStatus': inspection.capaStatus,
      'capaDescription': inspection.capaDescription,
      'capaAssignedTo': inspection.capaAssignedTo,
      'capaTargetDate': inspection.capaTargetDate,
      'capaCompletionDate': inspection.capaCompletionDate,
      'capaActions': inspection.capaActions,
      'items': inspection.items
          .map((item) => {
        'materialCode': item.materialCode,
        'materialDescription': item.materialDescription,
                'unit': item.unit,
                'category': item.category,
                'receivedQty': item.receivedQty,
                'costPerUnit': item.costPerUnit,
                'totalCost': item.totalCost,
                'sampleSize': item.sampleSize,
                'inspectedQty': item.inspectedQty,
        'acceptedQty': item.acceptedQty,
        'rejectedQty': item.rejectedQty,
                'pendingQty': item.pendingQty,
        'usageDecision': item.usageDecision,
                'receivedDate': item.receivedDate,
                'expirationDate': item.expirationDate,
                'capaRequired': item.capaRequired,
                'inspectionRemark': item.inspectionRemark,
                'grnQuantities':
                    item.grnQuantities.map((key, value) => MapEntry(key, {
          'receivedQty': value.receivedQty,
          'acceptedQty': value.acceptedQty,
          'rejectedQty': value.rejectedQty,
          'usageDecision': value.usageDecision,
          'poNo': value.poNo,
          'poDate': value.poDate,
                          'recheckType': value.recheckType,
                          'isSelected': value.isSelected,
                        })),
                'parameters': item.parameters
                    .map((param) => {
                          'parameter': param.parameter,
                          'isAcceptable': param.isAcceptable,
                          'observation': param.observation,
                          'result': param.result,
                        })
                    .toList(),
              })
          .toList(),
    };
  }

  @override
  QualityInspection fromMap(Map<String, dynamic> map) {
    return QualityInspection(
      inspectionNo: map['inspectionNo'] ?? '',
      inspectionDate: map['inspectionDate'] ?? '',
      grnNo: map['grnNo'] ?? '',
      supplierName: map['supplierName'] ?? '',
      poNo: map['poNo'] ?? '',
      billNo: map['billNo'] ?? '',
      billDate: map['billDate'] ?? '',
      receivedDate: map['receivedDate'] ?? '',
      grnDate: map['grnDate'] ?? '',
      inspectedBy: map['inspectedBy'] ?? '',
      approvedBy: map['approvedBy'] ?? '',
      status: map['status'] ?? 'Pending',
      parameterValidationTimestamp: map['parameterValidationTimestamp'],
      prNumbers: Map<String, String>.from(map['prNumbers'] ?? {}),
      jobNumbers: Map<String, String>.from(map['jobNumbers'] ?? {}),
      capaNo: map['capaNo'],
      capaStatus: map['capaStatus'] ?? 'Not Required',
      capaDescription: map['capaDescription'],
      capaAssignedTo: map['capaAssignedTo'],
      capaTargetDate: map['capaTargetDate'],
      capaCompletionDate: map['capaCompletionDate'],
      capaActions: List<String>.from(map['capaActions'] ?? []),
      items: (map['items'] as List<dynamic>?)
              ?.map((item) => InspectionItem(
                    materialCode: item['materialCode'] ?? '',
                    materialDescription: item['materialDescription'] ?? '',
                    unit: item['unit'] ?? '',
                    category: item['category'] ?? '',
                    receivedQty:
                        (item['receivedQty'] as num?)?.toDouble() ?? 0.0,
                    costPerUnit:
                        (item['costPerUnit'] as num?)?.toDouble() ?? 0.0,
                    totalCost: (item['totalCost'] as num?)?.toDouble() ?? 0.0,
                    sampleSize: (item['sampleSize'] as num?)?.toDouble() ?? 0.0,
                    inspectedQty:
                        (item['inspectedQty'] as num?)?.toDouble() ?? 0.0,
                    acceptedQty:
                        (item['acceptedQty'] as num?)?.toDouble() ?? 0.0,
                    rejectedQty:
                        (item['rejectedQty'] as num?)?.toDouble() ?? 0.0,
                    pendingQty: (item['pendingQty'] as num?)?.toDouble() ?? 0.0,
                    usageDecision: item['usageDecision'] ?? 'Lot Accepted',
                    receivedDate: item['receivedDate'] ?? '',
                    expirationDate: item['expirationDate'] ?? '',
                    capaRequired: item['capaRequired'] ?? false,
                    inspectionRemark: item['inspectionRemark'],
                    grnQuantities: (item['grnQuantities']
                                as Map<String, dynamic>?)
                            ?.map((key, value) {
                          print(
                              'DEBUG: Deserializing grnQuantities for key: $key, value: $value');
                          return MapEntry(
                              key,
                              InspectionGRNQuantity(
                                receivedQty: (value['receivedQty'] as num?)
                                        ?.toDouble() ??
                                    0.0,
                                acceptedQty: (value['acceptedQty'] as num?)
                                        ?.toDouble() ??
                                    0.0,
                                rejectedQty: (value['rejectedQty'] as num?)
                                        ?.toDouble() ??
                                    0.0,
                                usageDecision:
                                    value['usageDecision'] ?? 'Lot Accepted',
                                poNo: value['poNo'],
                                poDate: value['poDate'],
                                recheckType: value['recheckType'],
                                isSelected: value['isSelected'] ?? false,
                              ));
                        }) ??
                        {},
                    parameters: (item['parameters'] as List<dynamic>?)
                            ?.map((param) => QualityParameter(
                                  parameter: param['parameter'] ?? '',
                                  isAcceptable: param['isAcceptable'] ?? true,
                                  observation: param['observation'] ?? '',
                                  result: param['result'] ?? 'OK',
                                ))
                            .toList() ??
                        [],
                  ))
              .toList() ??
          [],
    );
  }
}
