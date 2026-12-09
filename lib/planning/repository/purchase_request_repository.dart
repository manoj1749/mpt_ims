import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/planning/data/models/purchase_request.dart';
import 'package:mpt_ims/planning/data/models/pr_item.dart';

/// Purchase requests in Firestore collection 'purchase_requests', keyed by PR number.
class PurchaseRequestRepository extends FirestoreRepository<PurchaseRequest> {
  PurchaseRequestRepository(Box<PurchaseRequest> box) : super(box, 'purchase_requests');

  @override
  Map<String, dynamic> toMap(PurchaseRequest request) {
    return {
      'prNo': request.prNo,
      'date': request.date,
      'requiredBy': request.requiredBy,
      'status': request.status,
      'jobNo': request.jobNo,
      'customerId': request.customerId,
      'customerName': request.customerName,
      'items': request.items
          .map((item) => {
                'materialCode': item.materialCode,
                'materialDescription': item.materialDescription,
                'unit': item.unit,
                'quantity': item.quantity,
                'prNo': item.prNo,
                'orderedQuantities': item.orderedQuantities,
                'totalReceivedQuantity': item.totalReceivedQuantity,
              })
          .toList(),
    };
  }

  @override
  PurchaseRequest fromMap(Map<String, dynamic> map) {
    return PurchaseRequest(
      prNo: map['prNo'] ?? '',
      date: map['date'] ?? '',
      requiredBy: map['requiredBy'] ?? '',
      status: map['status'] ?? 'Draft',
      jobNo: map['jobNo'],
      customerId: map['customerId'],
      customerName: map['customerName'],
      items: (map['items'] as List<dynamic>?)
              ?.map((item) => PRItem(
                    materialCode: item['materialCode'] ?? '',
                    materialDescription: item['materialDescription'] ?? '',
                    unit: item['unit'] ?? '',
                    quantity: item['quantity'] ?? '',
                    prNo: item['prNo'] ?? '',
                    orderedQuantities: Map<String, double>.from(
                        item['orderedQuantities'] ?? {}),
                    totalReceivedQuantity:
                        (item['totalReceivedQuantity'] as num?)?.toDouble() ??
                            0.0,
                  ))
              .toList() ??
          [],
    );
  }

  @override
  String idOf(PurchaseRequest request) => request.prNo;
}
