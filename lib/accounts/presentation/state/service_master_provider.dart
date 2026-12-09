import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/accounts/data/models/service_master.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/accounts/repository/service_master_repository.dart';

final serviceMasterBoxProvider = Provider<Box<ServiceMaster>>((ref) {
  throw UnimplementedError();
});

final serviceMasterProvider =
    StateNotifierProvider<ServiceMasterNotifier, List<ServiceMaster>>(
  (ref) => ServiceMasterNotifier(ref.read(serviceMasterBoxProvider)),
);

class ServiceMasterNotifier extends BaseProvider<ServiceMaster> {
  ServiceMasterNotifier(Box<ServiceMaster> box) : super(ServiceMasterRepository(box));

  Future<void> loadServices() => loadData();
  Future<void> addService(ServiceMaster service) => add(service);
  Future<void> updateService(ServiceMaster service) => update(service);
  Future<void> deleteService(ServiceMaster service) => delete(service);
}
