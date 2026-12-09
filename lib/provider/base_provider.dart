import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart'; // Added for WidgetsBinding
import '../utils/company_config.dart';
import '../utils/app_diagnostic_logger.dart';

/// Applies live changes to a list by ID: a non-null model replaces the item
/// with that ID (or is appended), a null model removes it. Untouched items
/// keep their instances.
List<T> mergeChangesById<T>(
  List<T> current,
  Iterable<(String, T?)> changes,
  String Function(T) idOf,
) {
  final result = [...current];
  for (final (id, model) in changes) {
    final i = result.indexWhere((item) => idOf(item) == id);
    if (model == null) {
      if (i != -1) result.removeAt(i);
    } else if (i != -1) {
      result[i] = model;
    } else {
      result.add(model);
    }
  }
  return result;
}

abstract class BaseProvider<T> extends StateNotifier<List<T>> {
  final Box<T> box;
  final String collectionName;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoaded = false;
  bool _isLoading = false;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  final Completer<void> _firstLoad = Completer<void>();
  bool _forceFetch = false;

  void _markFirstLoadDone() {
    if (!_firstLoad.isCompleted) _firstLoad.complete();
  }

  /// Resolves the actual Firestore collection reference. Shared collections
  /// go under the 'Shared' root document; all others go under the
  /// company-specific root ('Magnet' or 'Aimant').
  /// Structure: {root}/{collectionName}/{docId}
  CollectionReference<Map<String, dynamic>> get _firestoreCollection {
    final root = sharedCollections.contains(collectionName)
        ? firestoreSharedRoot
        : firestoreRootCollection;
    return _firestore.collection(root).doc(root).collection(collectionName);
  }

  BaseProvider(this.box, this.collectionName) : super([]) {
    _subscribe();
  }

  /// Live Firestore subscription. The first snapshot is the full load; later
  /// snapshots apply only the changed docs, so every screen watching this
  /// provider updates as soon as anyone (any machine) changes the data.
  void _subscribe() {
    _subscription?.cancel();
    _subscription = _firestoreCollection.snapshots().listen(
      _onSnapshot,
      onError: (Object e, StackTrace stackTrace) {
        AppDiagnosticLogger.write(
            'Live sync failed: $collectionName; error=$e\n$stackTrace');
        print('Live sync error for $collectionName: $e');
        if (!_isLoaded && mounted && box.isNotEmpty) {
          state = box.values.toList(); // offline fallback to Hive cache
        }
        _markFirstLoadDone();
        // Firestore closes the stream after an error; resubscribe shortly.
        Future.delayed(const Duration(seconds: 30), () {
          if (mounted) _subscribe();
        });
      },
    );
  }

  Future<void> _onSnapshot(
      QuerySnapshot<Map<String, dynamic>> snapshot) async {
    if (!mounted) return;

    if (!_isLoaded) {
      // An empty cache-only snapshot (offline start) must not wipe Hive.
      if (snapshot.metadata.isFromCache && snapshot.docs.isEmpty) {
        if (box.isNotEmpty) state = box.values.toList();
        _markFirstLoadDone();
        return;
      }
      await _replaceAll(snapshot.docs);
      return;
    }

    final changes = <(String, T?)>[];
    for (final change in snapshot.docChanges) {
      // Our own writes were already applied optimistically by add/update/delete.
      if (change.doc.metadata.hasPendingWrites) continue;
      final data = change.doc.data();
      if (data == null) continue;
      try {
        final model = mapToModel(data);
        final id = getModelId(model);
        changes.add(
            (id, change.type == DocumentChangeType.removed ? null : model));
      } catch (e) {
        print('Error parsing live change ${change.doc.id} in $collectionName: $e');
      }
    }
    if (changes.isEmpty) return;

    state = mergeChangesById(state, changes, getModelId);

    // Mirror into the Hive offline cache.
    for (final (id, model) in changes) {
      final index =
          box.values.toList().indexWhere((item) => getModelId(item) == id);
      if (index != -1) await box.deleteAt(index);
      if (model != null) await box.add(model);
    }
  }

  /// Replaces state and the Hive cache with a full set of Firestore docs.
  Future<void> _replaceAll(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) async {
    final List<T> firebaseData = [];
    for (var doc in docs) {
      try {
        firebaseData.add(mapToModel(doc.data()));
      } catch (e) {
        print('Error parsing document ${doc.id} in $collectionName: $e');
      }
    }
    if (!mounted) return;

    state = firebaseData;
    _isLoaded = true;
    _markFirstLoadDone();
    AppDiagnosticLogger.write(
        'Provider load complete: $collectionName; items=${firebaseData.length}');

    AppDiagnosticLogger.write('Replacing Hive cache: $collectionName');
    await box.clear();
    for (final model in firebaseData) {
      await box.add(model);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  // Convert model to Map
  Map<String, dynamic> modelToMap(T model);

  // Convert Map to model
  T mapToModel(Map<String, dynamic> map);

  // Get unique identifier for the model
  String getModelId(T model);

  Future<void> loadData() async {
    // While live sync is running the data is already current, so screens that
    // call loadX() on open cost no reads. refresh() still forces a full fetch.
    if (!_forceFetch && _subscription != null) {
      await _firstLoad.future;
      return;
    }
    if (_isLoading) return; // Prevent concurrent loading
    _isLoading = true;

    // Always try to load fresh data from Firebase first
    try {
      print('Loading fresh data from Firebase for $collectionName...');
      AppDiagnosticLogger.write('Firestore fetch started: $collectionName');

      // Fetch from Firestore
      final querySnapshot = await _firestoreCollection.get();
      AppDiagnosticLogger.write(
          'Firestore fetch completed: $collectionName; docs=${querySnapshot.docs.length}');
      print(
          'Found ${querySnapshot.docs.length} documents in Firebase for $collectionName');

      // Clear existing local data
      AppDiagnosticLogger.write('Replacing Hive cache: $collectionName');
      await box.clear();

      final List<T> firebaseData = [];

      // Add new data to Hive (for offline caching)
      for (var doc in querySnapshot.docs) {
        try {
          final model = mapToModel(doc.data());
          await box.add(model);
          firebaseData.add(model);
        } catch (e) {
          print('Error parsing document ${doc.id} in $collectionName: $e');
        }
      }

      // Update state with fresh Firebase data
      if (mounted) {
        state = firebaseData;
        _isLoaded = true;
        AppDiagnosticLogger.write(
            'Provider load complete: $collectionName; items=${firebaseData.length}');
        print(
            'Successfully loaded ${firebaseData.length} items from Firebase for $collectionName');
      }
    } catch (e, stackTrace) {
      AppDiagnosticLogger.write(
          'Provider load failed: $collectionName; error=$e\n$stackTrace');
      print('Error loading from Firebase for $collectionName: $e');

      // Fallback: Load from local Hive cache if Firebase fails
      print('Falling back to local cache for $collectionName...');
      final localData = box.values.toList();

      if (localData.isNotEmpty && mounted) {
        state = localData;
        _isLoaded = true;
        print(
            'Loaded ${localData.length} items from local cache for $collectionName');
      } else {
        print('No local cache available for $collectionName');
        state = [];
        _isLoaded = true;
      }
    } finally {
      _isLoading = false;
    }
  }

  Future<void> add(T model) async {
    try {
      // 1. Add to local state immediately (optimistic update)
      state = [...state, model];

      // 2. Add to local Hive cache
      await box.add(model);

      // 3. Sync to Firebase in background
      final data = modelToMap(model);
      data['createdAt'] = FieldValue.serverTimestamp();
      data['createdBy'] = _auth.currentUser?.email ?? 'unknown';

      await _firestoreCollection.doc(getModelId(model)).set(data);

      print('Successfully added ${getModelId(model)} to $collectionName');
    } catch (e) {
      print('Error adding to $collectionName: $e');
      // Revert optimistic update on error
      await refresh();
      rethrow;
    }
  }

  Future<void> update(T model) async {
    try {
      // 1. Update local state immediately (optimistic update)
      final modelId = getModelId(model);
      final currentIndex =
          state.indexWhere((item) => getModelId(item) == modelId);
      if (currentIndex != -1) {
        final newState = [...state];
        newState[currentIndex] = model;
        state = newState;
      }

      // 2. Update in local Hive cache
      // Find and remove existing model
      final existingIndex = box.values
          .toList()
          .indexWhere((item) => getModelId(item) == getModelId(model));
      if (existingIndex != -1) {
        await box.deleteAt(existingIndex);
      }
      await box.add(model);

      // 3. Sync to Firebase in background
      final data = modelToMap(model);
      data['updatedAt'] = FieldValue.serverTimestamp();
      data['updatedBy'] = _auth.currentUser?.email ?? 'unknown';

      // Use .set() instead of .update() to handle cases where document might not exist
      await _firestoreCollection.doc(getModelId(model)).set(data);

      print('Successfully updated ${getModelId(model)} in $collectionName');
    } catch (e) {
      print('Error updating in $collectionName: $e');
      // Revert optimistic update on error
      await refresh();
      rethrow;
    }
  }

  Future<bool> delete(T model) async {
    try {
      final modelId = getModelId(model);

      // 1. Remove from local state immediately
      state = state.where((item) => getModelId(item) != modelId).toList();

      // 2. Remove from local Hive cache
      final existingIndex =
          box.values.toList().indexWhere((item) => getModelId(item) == modelId);
      if (existingIndex != -1) {
        await box.deleteAt(existingIndex);
      }

      // 3. Delete from Firebase in background
      await _firestoreCollection.doc(modelId).delete();

      print('Successfully deleted $modelId from $collectionName');
      return true;
    } catch (e) {
      print('Error deleting from $collectionName: $e');
      // Revert optimistic update on error
      await refresh();
      return false;
    }
  }

  // Force refresh data from Firebase
  Future<void> refresh() async {
    _isLoaded = false;
    _forceFetch = true;
    try {
      await loadData();
    } finally {
      _forceFetch = false;
    }
  }

  // Optional: Search functionality
  List<T> search(String query, bool Function(T item, String query) matcher) {
    final lowercaseQuery = query.toLowerCase();
    return state.where((item) => matcher(item, lowercaseQuery)).toList();
  }
}
