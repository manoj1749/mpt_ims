import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/stores/data/models/material_issue_item.dart';
import 'package:mpt_ims/stores/data/models/material_issue.dart';

class MaterialIssueRepository extends FirestoreRepository<MaterialIssue> {
  MaterialIssueRepository(Box<MaterialIssue> box)
      : super(box, 'material_issues');

  @override
  String idOf(MaterialIssue issue) => issue.issueNo;

  @override
  Map<String, dynamic> toMap(MaterialIssue issue) {
    return {
      'issueNo': issue.issueNo,
      'issueDate': issue.issueDate,
      'issuedTo': issue.issuedTo,
      'items': issue.items
          .map((item) => {
                'materialCode': item.materialCode,
                'materialDescription': item.materialDescription,
                'unit': item.unit,
                'quantity': item.quantity,
                'mrDetails': item.mrDetails.map((key, value) => MapEntry(key, {
                      'mrNo': value.mrNo,
                      'jobNo': value.jobNo,
                      'quantity': value.quantity,
                      'prNo': value.prNo,
                    })),
                'issuedQuantities': item.issuedQuantities,
                'prMapping': item.prMapping,
              })
          .toList(),
    };
  }

  @override
  MaterialIssue fromMap(Map<String, dynamic> map) {
    return MaterialIssue(
      issueNo: map['issueNo'] ?? '',
      issueDate: map['issueDate'] ?? '',
      issuedTo: map['issuedTo'] ?? '',
      items: (map['items'] as List<dynamic>?)?.map((item) {
            final mrDetailsMap = <String, ItemMRDetails>{};
            if (item['mrDetails'] != null) {
              (item['mrDetails'] as Map<String, dynamic>).forEach((key, value) {
                mrDetailsMap[key] = ItemMRDetails(
                  mrNo: value['mrNo'] ?? '',
                  jobNo: value['jobNo'] ?? '',
                  quantity: (value['quantity'] as num?)?.toDouble() ?? 0.0,
                  prNo: value['prNo'],
                );
              });
            }

            return MaterialIssueItem(
              materialCode: item['materialCode'] ?? '',
              materialDescription: item['materialDescription'] ?? '',
              unit: item['unit'] ?? '',
              quantity: (item['quantity'] as num?)?.toDouble() ?? 0.0,
              mrDetails: mrDetailsMap,
              issuedQuantities:
                  Map<String, double>.from(item['issuedQuantities'] ?? {}),
              prMapping: Map<String, String>.from(item['prMapping'] ?? {}),
            );
          }).toList() ??
          [],
    );
  }
}
