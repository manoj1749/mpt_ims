import 'package:flutter_test/flutter_test.dart';
import 'package:mpt_ims/core/state/base_provider.dart';

void main() {
  test('mergeChangesById replaces, appends, removes and keeps untouched items',
      () {
    final a = {'id': 'A', 'v': 1};
    final b = {'id': 'B', 'v': 1};
    final c = {'id': 'C', 'v': 1};
    final b2 = {'id': 'B', 'v': 2};
    final d = {'id': 'D', 'v': 1};

    final result = mergeChangesById<Map<String, Object>>(
      [a, b, c],
      [('B', b2), ('C', null), ('D', d), ('Z', null)],
      (m) => m['id'] as String,
    );

    expect(result, [a, b2, d]);
    expect(identical(result.first, a), isTrue); // untouched instance kept
  });
}
