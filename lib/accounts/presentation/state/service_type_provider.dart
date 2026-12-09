import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/accounts/data/models/service_type.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/accounts/repository/service_type_repository.dart';

final serviceTypeBoxProvider = Provider<Box<ServiceType>>((ref) {
  if (Hive.isBoxOpen('serviceTypes')) {
    return Hive.box<ServiceType>('serviceTypes');
  }
  throw UnimplementedError();
});

final serviceTypeProvider =
    StateNotifierProvider<ServiceTypeNotifier, List<ServiceType>>(
  (ref) => ServiceTypeNotifier(ref.read(serviceTypeBoxProvider)),
);

class ServiceTypeNotifier extends BaseProvider<ServiceType> {
  ServiceTypeNotifier(Box<ServiceType> box) : super(ServiceTypeRepository(box));

  Future<void> loadServiceTypes() => loadData();

  Future<void> addServiceType(String serviceName, String name) =>
      add(ServiceType(name: name, serviceName: serviceName));

  Future<void> deleteServiceType(ServiceType type) => delete(type);

  List<ServiceType> getTypesForService(String serviceName) {
    return state.where((t) => t.serviceName == serviceName).toList();
  }
}
