import 'package:mpt_ims/stocks/data/models/stock_maintenance.dart';

String normalizeStockJobNo(String jobNo) {
  final normalized = jobNo.trim();
  return normalized.isEmpty ? 'General' : normalized;
}

Map<String, double> availableStockByJob(Iterable<StockPRDetails> prDetails) {
  final result = <String, double>{};
  for (final prDetail in prDetails) {
    final available = prDetail.receivedQuantity - prDetail.issuedQuantity;
    if (available <= 0.0000001) continue;

    final jobNo = normalizeStockJobNo(prDetail.jobNo);
    result[jobNo] = (result[jobNo] ?? 0.0) + available;
  }
  return result;
}
