// ignore_for_file: avoid_print

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/core/utils/app_diagnostic_logger.dart';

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

/// State for one collection: the in-memory list every screen watches, kept
/// live from Firestore. All reads/writes go through [repository].
abstract class BaseProvider<T> extends StateNotifier<List<T>> {
  BaseProvider(this.repository) : super([]) {
    _subscribe();
  }

  final FirestoreRepository<T> repository;

  bool _isLoaded = false;
  bool _isLoading = false;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  final Completer<void> _firstLoad = Completer<void>();
  bool _forceFetch = false;

  // Pass-throughs kept so existing notifiers and pages work unchanged.
  Box<T> get box => repository.box;
  String get collectionName => repository.collectionName;
  Map<String, dynamic> modelToMap(T model) => repository.toMap(model);
  T mapToModel(Map<String, dynamic> map) => repository.fromMap(map);
  String getModelId(T model) => repository.idOf(model);

  void _markFirstLoadDone() {
    if (!_firstLoad.isCompleted) _firstLoad.complete();
  }

  /// Live Firestore subscription. The first snapshot is the full load; later
  /// snapshots apply only the changed docs, so every screen watching this
  /// provider updates as soon as anyone (any machine) changes the data.
  void _subscribe() {
    _subscription?.cancel();
    _subscription = repository.watchAll().listen(
      _onSnapshot,
      onError: (Object e, StackTrace stackTrace) {
        AppDiagnosticLogger.write(
            'Live sync failed: $collectionName; error=$e\n$stackTrace');
        print('Live sync error for $collectionName: $e');
        if (!_isLoaded && mounted && box.isNotEmpty) {
          state = repository.cached; // offline fallback to Hive cache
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
        if (box.isNotEmpty) state = repository.cached;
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
      if (model == null) {
        await repository.cacheRemove(id);
      } else {
        await repository.cachePut(model);
      }
    }
  }

  /// Replaces state and the Hive cache with a full set of Firestore docs.
  Future<void> _replaceAll(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) async {
    final models = _parse(docs);
    if (!mounted) return;

    state = models;
    _isLoaded = true;
    _markFirstLoadDone();
    AppDiagnosticLogger.write(
        'Provider load complete: $collectionName; items=${models.length}');
    AppDiagnosticLogger.write('Replacing Hive cache: $collectionName');
    await repository.cacheReplaceAll(models);
  }

  List<T> _parse(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    final models = <T>[];
    for (final doc in docs) {
      try {
        models.add(mapToModel(doc.data()));
      } catch (e) {
        print('Error parsing document ${doc.id} in $collectionName: $e');
      }
    }
    return models;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> loadData() async {
    // While live sync is running the data is already current, so screens that
    // call loadX() on open cost no reads. refresh() still forces a full fetch.
    if (!_forceFetch && _subscription != null) {
      await _firstLoad.future;
      return;
    }
    if (_isLoading) return; // Prevent concurrent loading
    _isLoading = true;

    try {
      AppDiagnosticLogger.write('Firestore fetch started: $collectionName');
      final docs = await repository.fetchAll();
      AppDiagnosticLogger.write(
          'Firestore fetch completed: $collectionName; docs=${docs.length}');

      final models = _parse(docs);
      AppDiagnosticLogger.write('Replacing Hive cache: $collectionName');
      await repository.cacheReplaceAll(models);

      if (mounted) {
        state = models;
        _isLoaded = true;
        AppDiagnosticLogger.write(
            'Provider load complete: $collectionName; items=${models.length}');
      }
    } catch (e, stackTrace) {
      AppDiagnosticLogger.write(
          'Provider load failed: $collectionName; error=$e\n$stackTrace');
      print('Error loading from Firebase for $collectionName: $e');

      // Fallback: Load from local Hive cache if Firebase fails
      final localData = repository.cached;
      if (localData.isNotEmpty && mounted) {
        state = localData;
      } else {
        state = [];
      }
      _isLoaded = true;
    } finally {
      _isLoading = false;
    }
  }

  Future<void> add(T model) async {
    try {
      // Optimistic: state and cache first, then Firestore.
      state = [...state, model];
      await box.add(model);
      await repository.create(model);
    } catch (e) {
      print('Error adding to $collectionName: $e');
      await refresh(); // revert the optimistic update
      rethrow;
    }
  }

  Future<void> update(T model) async {
    try {
      final modelId = getModelId(model);
      final currentIndex =
          state.indexWhere((item) => getModelId(item) == modelId);
      if (currentIndex != -1) {
        final newState = [...state];
        newState[currentIndex] = model;
        state = newState;
      }
      await repository.cachePut(model);
      await repository.save(model);
    } catch (e) {
      print('Error updating in $collectionName: $e');
      await refresh(); // revert the optimistic update
      rethrow;
    }
  }

  Future<bool> delete(T model) async {
    try {
      final modelId = getModelId(model);
      state = state.where((item) => getModelId(item) != modelId).toList();
      await repository.cacheRemove(modelId);
      await repository.remove(modelId);
      return true;
    } catch (e) {
      print('Error deleting from $collectionName: $e');
      await refresh(); // revert the optimistic update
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
