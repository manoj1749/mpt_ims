import 'package:hive/hive.dart';
import 'package:mpt_ims/stores/data/models/material_issue_item.dart';
part 'material_issue.g.dart';

@HiveType(typeId: 32)
class MaterialIssue extends HiveObject {
  @HiveField(0)
  String issueNo;

  @HiveField(1)
  String issueDate;

  @HiveField(2)
  String issuedTo; // Department or person name

  @HiveField(3)
  List<MaterialIssueItem> items;

  // Get all unique job numbers from all items
  Set<String> get jobNumbers {
    final jobs = <String>{};
    for (var item in items) {
      for (var mrDetail in item.mrDetails.values) {
        if (mrDetail.jobNo.isNotEmpty && mrDetail.jobNo != 'General') {
          jobs.add(mrDetail.jobNo);
        }
      }
    }
    return jobs;
  }

  // Get a formatted string for job number display
  String get formattedJobNo {
    final jobs = jobNumbers;
    if (jobs.isEmpty) {
      return 'General Stock';
    } else if (jobs.length == 1) {
      return jobs.first;
    } else {
      return jobs.join(', ');
    }
  }

  MaterialIssue({
    required this.issueNo,
    required this.issueDate,
    required this.issuedTo,
    required this.items,
  });

  MaterialIssue copyWith({
    String? issueNo,
    String? issueDate,
    String? issuedTo,
    List<MaterialIssueItem>? items,
  }) {
    return MaterialIssue(
      issueNo: issueNo ?? this.issueNo,
      issueDate: issueDate ?? this.issueDate,
      issuedTo: issuedTo ?? this.issuedTo,
      items: items ?? this.items.map((item) => item.copyWith()).toList(),
    );
  }
}
