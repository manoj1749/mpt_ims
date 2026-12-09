import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/design/data/models/universal_parameter.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/design/repository/universal_parameter_repository.dart';

final universalParameterBoxProvider = Provider<Box<UniversalParameter>>((ref) {
  throw UnimplementedError();
});

final universalParameterProvider =
    StateNotifierProvider<UniversalParameterNotifier, List<UniversalParameter>>(
  (ref) => UniversalParameterNotifier(ref.read(universalParameterBoxProvider)),
);

class UniversalParameterNotifier extends BaseProvider<UniversalParameter> {
  UniversalParameterNotifier(Box<UniversalParameter> box)
      : super(UniversalParameterRepository(box));

  // Map old method names to new base provider methods
  Future<void> loadParameters() => loadData();
  Future<void> addParameter(String name) => add(UniversalParameter(name: name));
  Future<void> deleteParameter(UniversalParameter parameter) =>
      delete(parameter);
  Future<void> removeParameter(UniversalParameter parameter) =>
      delete(parameter);

  // Helper methods
  UniversalParameter? getParameterByName(String name) {
    try {
      return state.firstWhere((param) => param.name == name);
    } catch (_) {
      return null;
    }
  }
}
