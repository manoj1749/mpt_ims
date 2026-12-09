import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/design/data/models/material_rating_rule.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/design/repository/material_rating_rule_repository.dart';

final materialRatingRuleBoxProvider = Provider<Box<MaterialRatingRule>>((ref) {
  throw UnimplementedError();
});

final materialRatingRuleProvider =
    StateNotifierProvider<MaterialRatingRuleNotifier, List<MaterialRatingRule>>(
  (ref) => MaterialRatingRuleNotifier(ref.read(materialRatingRuleBoxProvider)),
);

class MaterialRatingRuleNotifier extends BaseProvider<MaterialRatingRule> {
  MaterialRatingRuleNotifier(Box<MaterialRatingRule> box)
      : super(MaterialRatingRuleRepository(box));

  // Convenience methods
  MaterialRatingRule? getByMaterialCode(String code) {
    try {
      return state.firstWhere((m) => m.materialCode == code);
    } catch (_) {
      return null;
    }
  }

  Future<void> upsertRule(MaterialRatingRule rule) async {
    final existing = getByMaterialCode(rule.materialCode);
    if (existing == null) {
      await add(rule);
    } else {
      await update(rule);
    }
  }
}
