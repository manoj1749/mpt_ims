import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/accounts/data/models/service_master.dart';

/// ServiceMaster records in Firestore collection 'serviceMasters'.
class ServiceMasterRepository extends FirestoreRepository<ServiceMaster> {
  ServiceMasterRepository(Box<ServiceMaster> box) : super(box, 'serviceMasters');

  @override
  Map<String, dynamic> toMap(ServiceMaster model) {
    return {
      'name': model.name,
      'serviceType': model.serviceType,
    };
  }

  @override
  ServiceMaster fromMap(Map<String, dynamic> map) {
    return ServiceMaster(
      name: map['name'] ?? '',
      serviceType: map['serviceType'] ?? '',
    );
  }

  @override
  String idOf(ServiceMaster model) => model.name;
}
