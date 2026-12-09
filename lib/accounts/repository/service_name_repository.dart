import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/accounts/data/models/service_name.dart';

/// ServiceName records in Firestore collection 'serviceNames'.
class ServiceNameRepository extends FirestoreRepository<ServiceName> {
  ServiceNameRepository(Box<ServiceName> box) : super(box, 'serviceNames');

  @override
  Map<String, dynamic> toMap(ServiceName model) {
    return {
      'name': model.name,
    };
  }

  @override
  ServiceName fromMap(Map<String, dynamic> map) {
    return ServiceName(
      name: map['name'] ?? '',
    );
  }

  @override
  String idOf(ServiceName model) => model.name;
}
