import 'package:flutter_test/flutter_test.dart';
import 'package:mpt_ims/stores/data/models/store_inward.dart';
import 'package:mpt_ims/accounts/presentation/pages/invoice_receipt_page.dart';

StoreInward _grn(List<(double, String)> qtyRate) => StoreInward(
      grnNo: 'GR1',
      grnDate: '2026-11-24',
      supplierName: 'S',
      poNo: 'PO1',
      poDate: '',
      invoiceNo: '1',
      invoiceDate: '',
      invoiceAmount: 0,
      receivedBy: '',
      checkedBy: '',
      items: [
        for (final (qty, rate) in qtyRate)
          InwardItem(
            materialCode: 'M',
            materialDescription: 'D',
            unit: 'NOS',
            orderedQty: qty,
            receivedQty: qty,
            acceptedQty: 0,
            rejectedQty: 0,
            costPerUnit: rate,
          ),
      ],
    );

void main() {
  test('intra-state: CGST + SGST on value, no IGST', () {
    final t = invoiceTotals(_grn([(10, '100'), (5, '20')]), '', '9%', '9%');
    expect(t.value, 1100);
    expect(t.cgst, closeTo(99, 1e-9));
    expect(t.sgst, closeTo(99, 1e-9));
    expect(t.igst, 0);
    expect(t.grandTotal, closeTo(1298, 1e-9));
  });

  test('inter-state: IGST only', () {
    final t = invoiceTotals(_grn([(2, '50')]), '18', '9', '9');
    expect(t.igst, closeTo(18, 1e-9));
    expect(t.cgst + t.sgst, 0);
    expect(t.grandTotal, closeTo(118, 1e-9));
  });
}
