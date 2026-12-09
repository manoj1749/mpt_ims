import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/stores/data/models/material_request_item.dart';
import 'package:mpt_ims/stores/data/models/material_request.dart';

class MaterialRequestRepository extends FirestoreRepository<MaterialRequest> {
  MaterialRequestRepository(Box<MaterialRequest> box)
      : super(box, 'material_requests');

  @override
  String idOf(MaterialRequest request) => request.issueNo;

  @override
  Map<String, dynamic> toMap(MaterialRequest request) {
    return {
      'issueNo': request.issueNo,
      'date': request.date,
      'issuedBy': request.issuedBy,
      'status': request.status,
      'jobNo': request.jobNo,
      'items': request.items
          .map((item) => {
                'materialCode': item.materialCode,
                'materialDescription': item.materialDescription,
                'unit': item.unit,
                'quantity': item.quantity,
                'issueNo': item.issueNo,
                'issuedQuantities': item.issuedQuantities,
              })
          .toList(),
    };
  }

  @override
  MaterialRequest fromMap(Map<String, dynamic> map) {
    return MaterialRequest(
      issueNo: map['issueNo'] ?? '',
      date: map['date'] ?? '',
      issuedBy: map['issuedBy'] ?? '',
      status: map['status'] ?? 'Draft',
      jobNo: map['jobNo'],
      items: (map['items'] as List<dynamic>?)
              ?.map((item) => MaterialRequestItem(
                    materialCode: item['materialCode'] ?? '',
                    materialDescription: item['materialDescription'] ?? '',
                    unit: item['unit'] ?? '',
                    quantity: item['quantity'] ?? '',
                    issueNo: item['issueNo'] ?? '',
                    issuedQuantities: Map<String, double>.from(
                        item['issuedQuantities'] ?? {}),
                  ))
              .toList() ??
          [],
    );
  }
}
