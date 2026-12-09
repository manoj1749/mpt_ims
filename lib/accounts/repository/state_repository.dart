import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/accounts/data/models/state.dart';

/// StateModel records in Firestore collection 'states'.
class StateRepository extends FirestoreRepository<StateModel> {
  StateRepository(Box<StateModel> box) : super(box, 'states');

  @override
  Map<String, dynamic> toMap(StateModel state) {
    return {
      'name': state.name,
      'stateCode': state.stateCode,
    };
  }

  @override
  StateModel fromMap(Map<String, dynamic> map) {
    return StateModel(
      name: map['name'] ?? '',
      stateCode: map['stateCode'] ?? '',
    );
  }

  @override
  String idOf(StateModel state) => state.stateCode;
}
