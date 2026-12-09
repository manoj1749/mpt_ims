import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/stocks/data/models/customer_scope_stock_maintenance.dart';

class CustomerScopeStockMaintenanceRepository
    extends FirestoreRepository<CustomerScopeStockMaintenance> {
  CustomerScopeStockMaintenanceRepository(
      Box<CustomerScopeStockMaintenance> box)
      : super(box, 'customerScopeStockMaintenance');

  @override
  String idOf(CustomerScopeStockMaintenance stock) =>
      '${stock.customerId}_${stock.materialCode}';

  @override
  Map<String, dynamic> toMap(CustomerScopeStockMaintenance stock) {
    return {
      'materialCode': stock.materialCode,
      'materialDescription': stock.materialDescription,
      'unit': stock.unit,
      'storageLocation': stock.storageLocation,
      'rackNumber': stock.rackNumber,
      'currentStock': stock.currentStock,
      'stockUnderInspection': stock.stockUnderInspection,
      'customerName': stock.customerName,
      'customerId': stock.customerId,
      'totalStockValue': stock.totalStockValue,
      'grnDetails': stock.grnDetails.map((key, value) => MapEntry(key, {
            'grnNo': value.grnNo,
            'grnDate': value.grnDate,
            'receivedQuantity': value.receivedQuantity,
            'acceptedQuantity': value.acceptedQuantity,
            'rejectedQuantity': value.rejectedQuantity,
            'rate': value.rate,
            'issuedQuantity': value.issuedQuantity,
            'issuedQuantities': value.issuedQuantities,
          })),
      'jobDetails': stock.jobDetails.map((key, value) => MapEntry(key, {
            'jobNo': value.jobNo,
            'allocatedQuantity': value.allocatedQuantity,
            'consumedQuantity': value.consumedQuantity,
          })),
    };
  }

  @override
  CustomerScopeStockMaintenance fromMap(Map<String, dynamic> map) {
    final stock = CustomerScopeStockMaintenance(
      materialCode: map['materialCode'] ?? '',
      materialDescription: map['materialDescription'] ?? '',
      unit: map['unit'] ?? '',
      storageLocation: map['storageLocation'] ?? '',
      rackNumber: map['rackNumber'] ?? '',
      customerName: map['customerName'] ?? '',
      customerId: map['customerId'] ?? '',
      currentStock: (map['currentStock'] as num?)?.toDouble() ?? 0.0,
      stockUnderInspection:
          (map['stockUnderInspection'] as num?)?.toDouble() ?? 0.0,
      totalStockValue: (map['totalStockValue'] as num?)?.toDouble() ?? 0.0,
    );

    // Load GRN details
    if (map['grnDetails'] != null) {
      (map['grnDetails'] as Map<String, dynamic>).forEach((key, value) {
        stock.grnDetails[key] = CustomerScopeGRNDetails(
          grnNo: value['grnNo'] ?? '',
          grnDate: value['grnDate'] ?? '',
          receivedQuantity:
              (value['receivedQuantity'] as num?)?.toDouble() ?? 0.0,
          acceptedQuantity:
              (value['acceptedQuantity'] as num?)?.toDouble() ?? 0.0,
          rejectedQuantity:
              (value['rejectedQuantity'] as num?)?.toDouble() ?? 0.0,
          rate: (value['rate'] as num?)?.toDouble() ?? 0.0,
          issuedQuantity: (value['issuedQuantity'] as num?)?.toDouble() ?? 0.0,
          issuedQuantities:
              (value['issuedQuantities'] as Map<String, dynamic>?)?.map(
                    (key, value) => MapEntry(key, (value as num).toDouble()),
                  ) ??
                  {},
        );
      });
    }

    // Load Job details
    if (map['jobDetails'] != null) {
      (map['jobDetails'] as Map<String, dynamic>).forEach((key, value) {
        stock.jobDetails[key] = CustomerScopeJobDetails(
          jobNo: value['jobNo'] ?? '',
          allocatedQuantity:
              (value['allocatedQuantity'] as num?)?.toDouble() ?? 0.0,
          consumedQuantity:
              (value['consumedQuantity'] as num?)?.toDouble() ?? 0.0,
        );
      });
    }

    return stock;
  }
}
