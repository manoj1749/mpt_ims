import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/design/data/models/material_rating_rule.dart';

class MaterialRatingRuleRepository extends FirestoreRepository<MaterialRatingRule> {
  MaterialRatingRuleRepository(Box<MaterialRatingRule> box) : super(box, 'materialRatingRules');

  @override
  String idOf(MaterialRatingRule model) => model.materialCode;

  @override
  Map<String, dynamic> toMap(MaterialRatingRule model) {
    return {
      'materialCode': model.materialCode,
      'lotAcceptedRating': model.lotAcceptedRating,
      'lotRejectedRating': model.lotRejectedRating,
      'partialAcceptanceSlabs': model.partialAcceptanceSlabs
          .map((e) => {
                'minPercent': e.minPercent,
                'maxPercent': e.maxPercent,
                'rating': e.rating,
              })
          .toList(),
      'recheck100Slabs': model.recheck100Slabs
          .map((e) => {
                'minPercent': e.minPercent,
                'maxPercent': e.maxPercent,
                'rating': e.rating,
              })
          .toList(),
    };
  }

  @override
  MaterialRatingRule fromMap(Map<String, dynamic> map) {
    List<dynamic> partial = map['partialAcceptanceSlabs'] ?? [];
    List<dynamic> recheck = map['recheck100Slabs'] ?? [];
    return MaterialRatingRule(
      materialCode: map['materialCode'] ?? '',
      lotAcceptedRating: (map['lotAcceptedRating'] ?? 5).toDouble(),
      lotRejectedRating: (map['lotRejectedRating'] ?? 0).toDouble(),
      partialAcceptanceSlabs: partial
          .map((e) => RatingRange(
                minPercent: (e['minPercent'] as num).toDouble(),
                maxPercent: (e['maxPercent'] as num).toDouble(),
                rating: (e['rating'] as num).toDouble(),
              ))
          .toList(),
      recheck100Slabs: recheck
          .map((e) => RatingRange(
                minPercent: (e['minPercent'] as num).toDouble(),
                maxPercent: (e['maxPercent'] as num).toDouble(),
                rating: (e['rating'] as num).toDouble(),
              ))
          .toList(),
    );
  }
}
