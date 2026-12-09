import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/stocks/data/models/stock_maintenance.dart';

class StockMaintenanceRepository extends FirestoreRepository<StockMaintenance> {
  StockMaintenanceRepository(Box<StockMaintenance> box)
      : super(box, 'stockMaintenance');

  @override
  String idOf(StockMaintenance stock) => stock.materialCode;

  @override
  Map<String, dynamic> toMap(StockMaintenance stock) {
    return {
      'materialCode': stock.materialCode,
      'materialDescription': stock.materialDescription,
      'unit': stock.unit,
      'storageLocation': stock.storageLocation,
      'rackNumber': stock.rackNumber,
      'currentStock': stock.currentStock,
      'stockUnderInspection': stock.stockUnderInspection,
      'totalStockValue': stock.totalStockValue,
      'transferHistory': stock.transferHistory
          .map((e) => {
                'dateTime': e.dateTime,
                'basePrNo': e.basePrNo,
                'boardJobNo': e.boardJobNo,
                'fromJobNo': e.fromJobNo,
                'toJobNo': e.toJobNo,
                'quantity': e.quantity,
              })
          .toList(),
      'grnDetails': stock.grnDetails.map((key, value) => MapEntry(key, {
            'grnNo': value.grnNo,
            'grnDate': value.grnDate,
            'receivedQuantity': value.receivedQuantity,
            'acceptedQuantity': value.acceptedQuantity,
            'rejectedQuantity': value.rejectedQuantity,
            'vendorId': value.vendorId,
            'rate': value.rate,
            'issuedQuantity': value.issuedQuantity,
            'issuedQuantities': value.issuedQuantities,
          })),
      'poDetails': stock.poDetails.map((key, value) => MapEntry(key, {
            'poNo': value.poNo,
            'poDate': value.poDate,
            'orderedQuantity': value.orderedQuantity,
            'receivedQuantity': value.receivedQuantity,
            'vendorId': value.vendorId,
            'rate': value.rate,
            'receivedQuantities': value.receivedQuantities,
            'issuedQuantity': value.issuedQuantity,
            'issuedQuantities': value.issuedQuantities,
          })),
      'prDetails': stock.prDetails.map((key, value) => MapEntry(key, {
            'prNo': value.prNo,
            'prDate': value.prDate,
            'requestedQuantity': value.requestedQuantity,
            'orderedQuantity': value.orderedQuantity,
            'receivedQuantity': value.receivedQuantity,
            'issuedQuantity': value.issuedQuantity,
            'jobNo': value.jobNo,
          })),
      'jobDetails': stock.jobDetails.map((key, value) => MapEntry(key, {
            'jobNo': value.jobNo,
            'allocatedQuantity': value.allocatedQuantity,
            'consumedQuantity': value.consumedQuantity,
            'prNo': value.prNo,
          })),
      'vendorDetails': stock.vendorDetails.map((key, value) => MapEntry(key, {
            'vendorId': value.vendorId,
            'vendorName': value.vendorName,
            'quantity': value.quantity,
            'rate': value.rate,
            'lastPurchaseDate': value.lastPurchaseDate,
          })),
    };
  }

  @override
  StockMaintenance fromMap(Map<String, dynamic> map) {
    final stock = StockMaintenance(
      materialCode: map['materialCode'] ?? '',
      materialDescription: map['materialDescription'] ?? '',
      unit: map['unit'] ?? '',
      storageLocation: map['storageLocation'] ?? '',
      rackNumber: map['rackNumber'] ?? '',
      currentStock: (map['currentStock'] as num?)?.toDouble() ?? 0.0,
      stockUnderInspection:
          (map['stockUnderInspection'] as num?)?.toDouble() ?? 0.0,
      totalStockValue: (map['totalStockValue'] as num?)?.toDouble() ?? 0.0,
    );

    // Load Transfer history (optional/backward compatible)
    if (map['transferHistory'] is List) {
      for (final entry in (map['transferHistory'] as List)) {
        if (entry is Map) {
          stock.transferHistory.add(
            StockTransferHistoryEntry(
              dateTime: (entry['dateTime'] ?? '').toString(),
              basePrNo: (entry['basePrNo'] ?? '').toString(),
              boardJobNo: (entry['boardJobNo'] ?? '').toString(),
              fromJobNo: (entry['fromJobNo'] ?? '').toString(),
              toJobNo: (entry['toJobNo'] ?? '').toString(),
              quantity: (entry['quantity'] as num?)?.toDouble() ?? 0.0,
            ),
          );
        }
      }
    }

    // Load GRN details
    if (map['grnDetails'] != null) {
      (map['grnDetails'] as Map<String, dynamic>).forEach((key, value) {
        stock.grnDetails[key] = StockGRNDetails(
          grnNo: value['grnNo'] ?? '',
          grnDate: value['grnDate'] ?? '',
          receivedQuantity:
              (value['receivedQuantity'] as num?)?.toDouble() ?? 0.0,
          acceptedQuantity:
              (value['acceptedQuantity'] as num?)?.toDouble() ?? 0.0,
          rejectedQuantity:
              (value['rejectedQuantity'] as num?)?.toDouble() ?? 0.0,
          vendorId: value['vendorId'] ?? '',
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

    // Load PO details
    if (map['poDetails'] != null) {
      (map['poDetails'] as Map<String, dynamic>).forEach((key, value) {
        stock.poDetails[key] = StockPODetails(
          poNo: value['poNo'] ?? '',
          poDate: value['poDate'] ?? '',
          orderedQuantity:
              (value['orderedQuantity'] as num?)?.toDouble() ?? 0.0,
          receivedQuantity:
              (value['receivedQuantity'] as num?)?.toDouble() ?? 0.0,
          vendorId: value['vendorId'] ?? '',
          rate: (value['rate'] as num?)?.toDouble() ?? 0.0,
          receivedQuantities:
              (value['receivedQuantities'] as Map<String, dynamic>?)?.map(
                    (key, value) =>
                        MapEntry(key, Map<String, double>.from(value as Map)),
                  ) ??
                  {},
          issuedQuantity: (value['issuedQuantity'] as num?)?.toDouble() ?? 0.0,
          issuedQuantities:
              (value['issuedQuantities'] as Map<String, dynamic>?)?.map(
                    (key, value) => MapEntry(key, (value as num).toDouble()),
                  ) ??
                  {},
        );
      });
    }

    // Load PR details
    if (map['prDetails'] != null) {
      (map['prDetails'] as Map<String, dynamic>).forEach((key, value) {
        stock.prDetails[key] = StockPRDetails(
          prNo: value['prNo'] ?? '',
          prDate: value['prDate'] ?? '',
          requestedQuantity:
              (value['requestedQuantity'] as num?)?.toDouble() ?? 0.0,
          orderedQuantity:
              (value['orderedQuantity'] as num?)?.toDouble() ?? 0.0,
          receivedQuantity:
              (value['receivedQuantity'] as num?)?.toDouble() ?? 0.0,
          issuedQuantity: (value['issuedQuantity'] as num?)?.toDouble() ?? 0.0,
          jobNo: value['jobNo'] ?? '',
        );
      });
    }

    // Load Job details
    if (map['jobDetails'] != null) {
      (map['jobDetails'] as Map<String, dynamic>).forEach((key, value) {
        stock.jobDetails[key] = StockJobDetails(
          jobNo: value['jobNo'] ?? '',
          allocatedQuantity:
              (value['allocatedQuantity'] as num?)?.toDouble() ?? 0.0,
          consumedQuantity:
              (value['consumedQuantity'] as num?)?.toDouble() ?? 0.0,
          prNo: value['prNo'] ?? 'General',
        );
      });
    }

    // Load Vendor details
    if (map['vendorDetails'] != null) {
      (map['vendorDetails'] as Map<String, dynamic>).forEach((key, value) {
        stock.vendorDetails[key] = StockVendorDetails(
          vendorId: value['vendorId'] ?? '',
          vendorName: value['vendorName'] ?? '',
          quantity: (value['quantity'] as num?)?.toDouble() ?? 0.0,
          rate: (value['rate'] as num?)?.toDouble() ?? 0.0,
          lastPurchaseDate: value['lastPurchaseDate'] ?? '',
        );
      });
    }

    return stock;
  }
}
