import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/accounts/data/models/service_type.dart';

/// ServiceType records in Firestore collection 'serviceTypes'.
class ServiceTypeRepository extends FirestoreRepository<ServiceType> {
  ServiceTypeRepository(Box<ServiceType> box) : super(box, 'serviceTypes');

  @override
  Map<String, dynamic> toMap(ServiceType model) {
    return {
      'name': model.name,
      'serviceName': model.serviceName,
    };
  }

  @override
  ServiceType fromMap(Map<String, dynamic> map) {
    return ServiceType(
      name: map['name'] ?? '',
      serviceName: map['serviceName'] ?? '',
    );
  }

  @override
  String idOf(ServiceType model) => '${model.serviceName}_${model.name}';
}
