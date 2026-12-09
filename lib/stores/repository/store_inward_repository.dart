import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/stores/data/models/store_inward.dart';

class StoreInwardRepository extends FirestoreRepository<StoreInward> {
  StoreInwardRepository(Box<StoreInward> box) : super(box, 'storeInwards');

  @override
  String idOf(StoreInward inward) => inward.grnNo;

  @override
  Map<String, dynamic> toMap(StoreInward inward) {
    return {
      'grnNo': inward.grnNo,
      'grnDate': inward.grnDate,
      'supplierName': inward.supplierName,
      'poNo': inward.poNo,
      'poDate': inward.poDate,
      'invoiceNo': inward.invoiceNo,
      'invoiceDate': inward.invoiceDate,
      'invoiceAmount': inward.invoiceAmount,
      'receivedBy': inward.receivedBy,
      'checkedBy': inward.checkedBy,
      'status': inward.status,
      'isCustomerScope': inward.isCustomerScope,
      'customerId': inward.customerId,
      'customerName': inward.customerName,
      'supplierDcNo': inward.supplierDcNo,
      'items': inward.items
          .map((item) => {
                'materialCode': item.materialCode,
                'materialDescription': item.materialDescription,
                'unit': item.unit,
                'orderedQty': item.orderedQty,
                'receivedQty': item.receivedQty,
                'acceptedQty': item.acceptedQty,
                'rejectedQty': item.rejectedQty,
                'costPerUnit': item.costPerUnit,
                'prQuantities': item.prQuantities,
                'inspectionStatus':
                    item.inspectionStatus.map((key, value) => MapEntry(key, {
                          'inspectedQty': value.inspectedQty,
                          'acceptedQty': value.acceptedQty,
                          'rejectedQty': value.rejectedQty,
                          'status': value.status,
                        })),
                'prJobNumbers': item.prJobNumbers,
              })
          .toList(),
    };
  }

  @override
  StoreInward fromMap(Map<String, dynamic> data) {
    return StoreInward(
      grnNo: data['grnNo'] ?? '',
      grnDate: data['grnDate'] ?? '',
      supplierName: data['supplierName'] ?? '',
      poNo: data['poNo'] ?? '',
      poDate: data['poDate'] ?? '',
      invoiceNo: data['invoiceNo'] ?? '',
      invoiceDate: data['invoiceDate'] ?? '',
      invoiceAmount: (data['invoiceAmount'] as num?)?.toDouble() ?? 0.0,
      receivedBy: data['receivedBy'] ?? '',
      checkedBy: data['checkedBy'] ?? '',
      isCustomerScope: data['isCustomerScope'] ?? false,
      customerId: data['customerId'] ?? '',
      customerName: data['customerName'] ?? '',
      supplierDcNo: data['supplierDcNo'] ?? '',
      items: (data['items'] as List<dynamic>?)
              ?.map((item) => InwardItem(
                    materialCode: item['materialCode'] ?? '',
                    materialDescription: item['materialDescription'] ?? '',
                    unit: item['unit'] ?? '',
                    orderedQty: (item['orderedQty'] as num?)?.toDouble() ?? 0.0,
                    receivedQty:
                        (item['receivedQty'] as num?)?.toDouble() ?? 0.0,
                    acceptedQty:
                        (item['acceptedQty'] as num?)?.toDouble() ?? 0.0,
                    rejectedQty:
                        (item['rejectedQty'] as num?)?.toDouble() ?? 0.0,
                    costPerUnit: item['costPerUnit'] ?? '0',
                    prQuantities: (item['prQuantities']
                                as Map<String, dynamic>?)
                            ?.map((key, value) => MapEntry(
                                key,
                                (value as Map<String, dynamic>).map((k, v) =>
                                    MapEntry(k, (v as num).toDouble())))) ??
                        {},
                    inspectionStatus: (item['inspectionStatus']
                                as Map<String, dynamic>?)
                            ?.map((key, value) => MapEntry(
                                key,
                                InspectionQuantityStatus(
                                  inspectedQty: (value['inspectedQty'] as num?)
                                          ?.toDouble() ??
                                      0.0,
                                  acceptedQty: (value['acceptedQty'] as num?)
                                          ?.toDouble() ??
                                      0.0,
                                  rejectedQty: (value['rejectedQty'] as num?)
                                          ?.toDouble() ??
                                      0.0,
                                  status: value['status'] ?? 'Pending',
                                ))) ??
                        {},
                    prJobNumbers: (item['prJobNumbers']
                                as Map<String, dynamic>?)
                            ?.map((key, value) => MapEntry(
                                key,
                                (value as Map<String, dynamic>).map(
                                    (k, v) => MapEntry(k, v.toString())))) ??
                        {},
                  ))
              .toList() ??
          [],
    );
  }
}
