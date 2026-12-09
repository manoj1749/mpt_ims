import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/quality/data/models/quality.dart';

class QualityRepository extends FirestoreRepository<Quality> {
  QualityRepository(Box<Quality> box) : super(box, 'qualities');

  @override
  String idOf(Quality quality) => quality.name;

  @override
  Map<String, dynamic> toMap(Quality quality) {
    return {
      'name': quality.name,
    };
  }

  @override
  Quality fromMap(Map<String, dynamic> map) {
    return Quality(
      name: map['name'] ?? '',
    );
  }
}
