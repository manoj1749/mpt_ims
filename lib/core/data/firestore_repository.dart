import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/core/utils/company_config.dart';

/// Data access for one Firestore collection and its Hive offline cache.
///
/// Each feature has a repository that extends this and says how its model
/// maps to a Firestore document ([toMap], [fromMap], [idOf]). State notifiers
/// (see BaseProvider) never touch Firestore or Hive directly.
abstract class FirestoreRepository<T> {
  FirestoreRepository(this.box, this.collectionName);

  /// Hive box used as the offline cache (box names and type IDs unchanged).
  final Box<T> box;

  /// Firestore collection name (unchanged from before the refactor).
  final String collectionName;

  Map<String, dynamic> toMap(T model);
  T fromMap(Map<String, dynamic> map);
  String idOf(T model);

  /// Shared collections live under the 'Shared' root document; all others
  /// under the company root ('Magnet' or 'Aimant').
  /// Structure: {root}/{root}/{collectionName}/{docId}
  CollectionReference<Map<String, dynamic>> get collection {
    final root = sharedCollections.contains(collectionName)
        ? firestoreSharedRoot
        : firestoreRootCollection;
    return FirebaseFirestore.instance
        .collection(root)
        .doc(root)
        .collection(collectionName);
  }

  String get _userEmail =>
      FirebaseAuth.instance.currentUser?.email ?? 'unknown';

  // ---- Firestore ----

  /// Live updates for the whole collection.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchAll() =>
      collection.snapshots();

  /// One-time read of the whole collection.
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> fetchAll() async =>
      (await collection.get()).docs;

  /// Writes a new document (stamped createdAt/createdBy).
  Future<void> create(T model) => collection.doc(idOf(model)).set({
        ...toMap(model),
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': _userEmail,
      });

  /// Writes an existing document (stamped updatedAt/updatedBy). Uses set, so
  /// it also works when the document doesn't exist yet.
  Future<void> save(T model) => collection.doc(idOf(model)).set({
        ...toMap(model),
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': _userEmail,
      });

  Future<void> remove(String id) => collection.doc(id).delete();

  // ---- Hive offline cache ----

  List<T> get cached => box.values.toList();

  Future<void> cacheReplaceAll(List<T> models) async {
    await box.clear();
    for (final model in models) {
      await box.add(model);
    }
  }

  /// Adds or replaces the cached copy with the same ID.
  Future<void> cachePut(T model) async {
    await cacheRemove(idOf(model));
    await box.add(model);
  }

  Future<void> cacheRemove(String id) async {
    final index = box.values.toList().indexWhere((item) => idOf(item) == id);
    if (index != -1) await box.deleteAt(index);
  }
}
