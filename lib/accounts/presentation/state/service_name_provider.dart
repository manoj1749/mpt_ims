import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/accounts/data/models/service_name.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/accounts/repository/service_name_repository.dart';

final serviceNameBoxProvider = Provider<Box<ServiceName>>((ref) {
  if (Hive.isBoxOpen('serviceNames')) {
    return Hive.box<ServiceName>('serviceNames');
  }
  throw UnimplementedError();
});

final serviceNameProvider =
    StateNotifierProvider<ServiceNameNotifier, List<ServiceName>>(
  (ref) => ServiceNameNotifier(ref.read(serviceNameBoxProvider)),
);

class ServiceNameNotifier extends BaseProvider<ServiceName> {
  ServiceNameNotifier(Box<ServiceName> box) : super(ServiceNameRepository(box));

  Future<void> loadServiceNames() => loadData();
  Future<void> addServiceName(String name) => add(ServiceName(name: name));
  Future<void> deleteServiceName(ServiceName service) => delete(service);
}
