import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/quality/data/models/quality.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/quality/repository/quality_repository.dart';

final qualityBoxProvider = Provider<Box<Quality>>((ref) {
  throw UnimplementedError();
});

final qualityListProvider =
    StateNotifierProvider<QualityNotifier, List<Quality>>(
  (ref) => QualityNotifier(ref.read(qualityBoxProvider)),
);

class QualityNotifier extends BaseProvider<Quality> {
  QualityNotifier(Box<Quality> box) : super(QualityRepository(box));

  // Get quality by name
  Quality? getQualityByName(String name) {
    // Was `orElse: () => null as Quality`, which throws instead of returning null.
    return state.where((quality) => quality.name == name).firstOrNull;
  }

  // Search qualities
  List<Quality> searchQualities(String query) {
    return search(query, (quality, query) {
      return quality.name.toLowerCase().contains(query);
    });
  }
}
