import 'package:flutter_test/flutter_test.dart';
import 'package:mpt_ims/planning/presentation/pages/add_bill_of_preparation_page.dart';

void main() {
  test('board sheet layout becomes one row per material × CKT type', () {
    // Mirrors the sample: row 1 = CKT qtys, row 2 = headers.
    final rows = <List<dynamic>>[
      ['', '', '', '', 'SYPW221', 2, 7, '', '', ''],
      ['SCOPE', 'CATEGORY', 'SUB CATEGORY', 'CAT_NO', 'CAT_DESCRIPTION',
        'E_11_T', 'E_111_O', '200V', 'TQ TOTAL', 'TF TOTAL'],
      ['material_master', 'HW', 'BLUE', 'XS00044', 'M6 SCREW', 1, 3, 5, '', 23],
      ['customer_scope', 'FREE ISSUE', 'FUSE', 'SF90150', 'Fuse 16A', '', 2, '', '', 14],
      ['customer_scope', 'FREE ISSUE', 'CT', 'SPE01', 'CT', '', '', '', '', 0],
    ];

    final out = bopWideToLong(rows)!;
    expect(out.first, [
      'CKT Type', 'CKT Qty', 'Material Source', 'Material Code',
      'Description', 'Material Qty'
    ]);
    expect(out.skip(1).toList(), [
      ['E_11_T', '2', 'material_master', 'XS00044', 'M6 SCREW', '1'],
      ['E_111_O', '7', 'material_master', 'XS00044', 'M6 SCREW', '3'],
      // 200V has no CKT qty in row 1, so its 5 is skipped; zero rows dropped.
      ['E_111_O', '7', 'customer_scope', 'SF90150', 'Fuse 16A', '2'],
    ]);
  });

  test('other CSV layouts are left alone', () {
    expect(
        bopWideToLong([
          ['CKT Type', 'CKT Qty', 'Material Source', 'Material Code', 'Material Qty'],
        ]),
        isNull);
  });
}
