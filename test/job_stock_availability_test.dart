import 'package:flutter_test/flutter_test.dart';
import 'package:mpt_ims/stocks/data/models/stock_maintenance.dart';
import 'package:mpt_ims/stocks/data/job_stock_availability.dart';

void main() {
  test('groups available stock by trimmed board number', () {
    final availability = availableStockByJob([
      _bucket(jobNo: ' BOARD-1 ', received: 8, issued: 3),
      _bucket(jobNo: 'BOARD-1', received: 4, issued: 1),
      _bucket(jobNo: ' ', received: 2),
      _bucket(jobNo: 'BOARD-2', received: 5, issued: 5),
    ]);

    expect(availability, {'BOARD-1': 8, 'General': 2});
  });
}

StockPRDetails _bucket({
  required String jobNo,
  required double received,
  double issued = 0,
}) {
  return StockPRDetails(
    prNo: 'PR',
    prDate: '',
    requestedQuantity: received,
    orderedQuantity: received,
    receivedQuantity: received,
    issuedQuantity: issued,
    jobNo: jobNo,
  );
}
