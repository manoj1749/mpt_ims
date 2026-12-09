import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/design/data/models/universal_parameter.dart';

class UniversalParameterRepository extends FirestoreRepository<UniversalParameter> {
  UniversalParameterRepository(Box<UniversalParameter> box) : super(box, 'universalParameters');

  @override
  String idOf(UniversalParameter parameter) => parameter.name;

  @override
  Map<String, dynamic> toMap(UniversalParameter parameter) {
    return {
      'name': parameter.name,
    };
  }

  @override
  UniversalParameter fromMap(Map<String, dynamic> map) {
    return UniversalParameter(
      name: map['name'] ?? '',
    );
  }
}
