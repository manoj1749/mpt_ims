import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/purchase/data/models/purchase_order.dart';
import 'package:mpt_ims/purchase/data/models/po_item.dart';

/// Purchase orders in Firestore collection 'purchase_orders', keyed by PO number.
class PurchaseOrderRepository extends FirestoreRepository<PurchaseOrder> {
  PurchaseOrderRepository(Box<PurchaseOrder> box) : super(box, 'purchase_orders');

  @override
  Map<String, dynamic> toMap(PurchaseOrder order) {
    return {
      'poNo': order.poNo,
      'poDate': order.poDate,
      'supplierName': order.supplierName,
      'transport': order.transport,
      'deliveryRequirements': order.deliveryRequirements,
      'items': order.items
          .map((item) => {
                'materialCode': item.materialCode,
                'materialDescription': item.materialDescription,
                'unit': item.unit,
                'quantity': item.quantity,
                'costPerUnit': item.costPerUnit,
                'totalCost': item.totalCost,
                'saleRate': item.saleRate,
                'marginPerUnit': item.marginPerUnit,
                'totalMargin': item.totalMargin,
                'prDetails': item.prDetails.map((key, value) => MapEntry(key, {
                      'prNo': value.prNo,
                      'jobNo': value.jobNo,
                      'quantity': value.quantity,
                    })),
                'receivedQuantities': item.receivedQuantities,
                'originalCostPerUnit': item.originalCostPerUnit,
                'amendedCostPerUnit': item.amendedCostPerUnit,
                'amendmentHistory': item.amendmentHistory
                    .map((e) => {
                          'dateTime': e.dateTime,
                          'oldPrice': e.oldPrice,
                          'newPrice': e.newPrice,
                        })
                    .toList(),
                // Was missing, so line terms were lost on every reload.
                'termsAndConditions': item.termsAndConditions,
              })
          .toList(),
      'total': order.total,
      'igst': order.igst,
      'cgst': order.cgst,
      'sgst': order.sgst,
      'grandTotal': order.grandTotal,
      'status': order.status,
      'hasAmendments': order.hasAmendments,
      'isForeclosed': order.isForeclosed,
      'foreclosureReason': order.foreclosureReason,
      'foreclosureDate': order.foreclosureDate,
      'hasGR': order.hasGR,
      'previousPONo': order.previousPONo,
      'isServiceBill': order.isServiceBill,
    };
  }

  @override
  PurchaseOrder fromMap(Map<String, dynamic> map) {
    final items = (map['items'] as List<dynamic>? ?? [])
        .map((item) => POItem(
              materialCode: item['materialCode'] ?? '',
              materialDescription: item['materialDescription'] ?? '',
              unit: item['unit'] ?? '',
              quantity: item['quantity'] ?? '0',
              costPerUnit: item['costPerUnit'] ?? '0',
              totalCost: item['totalCost'] ?? '0',
              saleRate: item['saleRate'] ?? '0',
              marginPerUnit: item['marginPerUnit'] ?? '0',
              totalMargin: item['totalMargin'] ?? '0',
              prDetails: POItem.castPRDetails(item['prDetails']),
              receivedQuantities:
                  POItem.castReceivedQuantities(item['receivedQuantities']),
              originalCostPerUnit:
                  (item['originalCostPerUnit'] as num?)?.toDouble(),
              amendedCostPerUnit:
                  (item['amendedCostPerUnit'] as num?)?.toDouble(),
              amendmentHistory: (item['amendmentHistory'] as List<dynamic>?)
                      ?.map((e) => AmendmentEntry(
                            dateTime: e['dateTime'] ?? '',
                            oldPrice:
                                (e['oldPrice'] as num?)?.toDouble() ?? 0.0,
                            newPrice:
                                (e['newPrice'] as num?)?.toDouble() ?? 0.0,
                          ))
                      .toList() ??
                  [],
              termsAndConditions: item['termsAndConditions'],
            ))
        .toList();

    final inferredServiceBill = (map['poNo']?.toString().startsWith('SB-PO-') ??
            false) ||
        (items.isNotEmpty && items.every((i) => i.materialCode == 'SERVICE'));

    bool? parseBool(dynamic v) {
      if (v is bool) return v;
      if (v is num) return v != 0;
      if (v is String) {
        final s = v.trim().toLowerCase();
        if (s == 'true' || s == '1' || s == 'yes') return true;
        if (s == 'false' || s == '0' || s == 'no') return false;
      }
      return null;
    }

    final parsedIsServiceBill = parseBool(map['isServiceBill']);

    return PurchaseOrder(
      poNo: map['poNo'] ?? '',
      poDate: map['poDate'] ?? '',
      supplierName: map['supplierName'] ?? '',
      transport: map['transport'] ?? '',
      deliveryRequirements: map['deliveryRequirements'] ?? '',
      items: items,
      total: (map['total'] as num?)?.toDouble() ?? 0.0,
      igst: (map['igst'] as num?)?.toDouble() ?? 0.0,
      cgst: (map['cgst'] as num?)?.toDouble() ?? 0.0,
      sgst: (map['sgst'] as num?)?.toDouble() ?? 0.0,
      grandTotal: (map['grandTotal'] as num?)?.toDouble() ?? 0.0,
      status: map['status'],
      hasAmendments: map['hasAmendments'] ?? false,
      isForeclosed: map['isForeclosed'] ?? false,
      foreclosureReason: map['foreclosureReason'],
      foreclosureDate: map['foreclosureDate'],
      hasGR: map['hasGR'] ?? false,
      previousPONo: map['previousPONo'],
      isServiceBill: parsedIsServiceBill ?? inferredServiceBill,
    );
  }

  @override
  String idOf(PurchaseOrder order) => order.poNo;
}
