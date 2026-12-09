import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:mpt_ims/sales/data/models/sale_order.dart';
import 'package:mpt_ims/stores/data/models/store_inward.dart';
import 'package:mpt_ims/accounts/presentation/state/customer_provider.dart';
import 'package:mpt_ims/planning/presentation/state/purchase_request_provider.dart';
import 'package:mpt_ims/sales/presentation/state/sale_order_provider.dart';
import 'package:mpt_ims/stores/presentation/state/store_inward_provider.dart';
import 'package:mpt_ims/accounts/presentation/state/supplier_provider.dart';
import 'package:mpt_ims/shared/widgets/pluto_grid_configuration.dart';

/// Totals for one GR. Tax rates are percentages like '9%' or '18'; a
/// non-zero IGST means inter-state (IGST only), otherwise CGST + SGST.
class InvoiceTotals {
  final double value, cgst, sgst, igst;
  const InvoiceTotals(this.value, this.cgst, this.sgst, this.igst);
  double get gst => cgst + sgst + igst;
  double get grandTotal => value + gst;
}

double _pct(String rate) =>
    double.tryParse(rate.replaceAll('%', '').trim()) ?? 0.0;

InvoiceTotals invoiceTotals(
    StoreInward grn, String igstRate, String cgstRate, String sgstRate) {
  final value = grn.items.fold<double>(
      0.0, (sum, i) => sum + i.receivedQty * (double.tryParse(i.costPerUnit) ?? 0.0));
  final igst = _pct(igstRate);
  if (igst > 0) return InvoiceTotals(value, 0, 0, value * igst / 100);
  return InvoiceTotals(
      value, value * _pct(cgstRate) / 100, value * _pct(sgstRate) / 100, 0);
}

/// Invoice receipts, one row per GR (normal and customer scope), built live
/// from the GRs so it always matches them.
class InvoiceReceiptPage extends ConsumerWidget {
  const InvoiceReceiptPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grns = ref.watch(storeInwardProvider);
    final suppliers = ref.watch(supplierListProvider);
    final customers = ref.watch(customerListProvider);
    final requests = ref.watch(purchaseRequestListProvider);
    final saleOrders = ref.watch(saleOrderProvider);

    String money(double v) => v.toStringAsFixed(2);
    String taxCell(double v) => v > 0 ? money(v) : '-';

    final sorted = [...grns]..sort((a, b) => a.grnDate.compareTo(b.grnDate));
    final rows = <PlutoRow>[];
    for (final grn in sorted) {
      String gstNo, igst, cgst, sgst, orderNo, orderDate;
      if (grn.isCustomerScope) {
        final c = customers.firstWhereOrNull(
            (c) => c.name.trim() == grn.customerName.trim());
        gstNo = c?.gstNo ?? '';
        igst = c?.igst ?? '';
        cgst = c?.cgst ?? '';
        sgst = c?.sgst ?? '';
        // poNo holds the CFI PR numbers; their board's sale order carries the
        // customer's own PO number and date.
        final orders = grn.poNo
            .split(',')
            .map((p) => p.trim())
            .map((prNo) => requests.firstWhereOrNull((r) => r.prNo == prNo))
            .map((pr) => pr?.jobNo?.trim() ?? '')
            .where((job) => job.isNotEmpty)
            .map((job) => saleOrders.firstWhereOrNull(
                (o) => o.jobNo.trim() == job || o.boardNo.trim() == job))
            .whereType<SaleOrder>()
            .toList();
        orderNo = orders
            .map((o) => o.customerPoNo ?? '')
            .where((s) => s.isNotEmpty)
            .toSet()
            .join(', ');
        orderDate = orders
            .map((o) => o.customerPoDate ?? '')
            .where((s) => s.isNotEmpty)
            .toSet()
            .join(', ');
      } else {
        final s = suppliers.firstWhereOrNull(
            (s) => s.name.trim() == grn.supplierName.trim());
        gstNo = s?.gstNo ?? '';
        igst = s?.igst ?? '';
        cgst = s?.cgst ?? '';
        sgst = s?.sgst ?? '';
        orderNo = grn.poNo;
        orderDate = grn.poDate;
      }

      final t = invoiceTotals(grn, igst, cgst, sgst);
      rows.add(PlutoRow(cells: {
        'invoiceNo': PlutoCell(value: grn.invoiceNo),
        'invoiceDate': PlutoCell(value: grn.invoiceDate),
        'dcNo': PlutoCell(value: grn.supplierDcNo.isEmpty ? '-' : grn.supplierDcNo),
        'orderNo': PlutoCell(value: orderNo.isEmpty ? '-' : orderNo),
        'orderDate': PlutoCell(value: orderDate.isEmpty ? '-' : orderDate),
        'supplier': PlutoCell(value: grn.supplierName),
        'gstNo': PlutoCell(value: gstNo),
        'value': PlutoCell(value: money(t.value)),
        'cgst': PlutoCell(value: taxCell(t.cgst)),
        'sgst': PlutoCell(value: taxCell(t.sgst)),
        'igst': PlutoCell(value: taxCell(t.igst)),
        'gst': PlutoCell(value: money(t.gst)),
        'grandTotal': PlutoCell(value: money(t.grandTotal)),
        'grnNo': PlutoCell(value: grn.grnNo),
        'type': PlutoCell(value: grn.isCustomerScope ? 'Customer Scope' : 'Material Master'),
      }));
    }

    PlutoColumn col(String title, String field, double width,
            {bool right = false}) =>
        PlutoColumn(
          title: title,
          field: field,
          type: PlutoColumnType.text(),
          width: width,
          enableEditingMode: false,
          textAlign:
              right ? PlutoColumnTextAlign.right : PlutoColumnTextAlign.left,
        );

    final columns = [
      col('Invoice No', 'invoiceNo', 110),
      col('Invoice Date', 'invoiceDate', 110),
      col('DC No', 'dcNo', 110),
      col('Order No', 'orderNo', 130),
      col('Order Date', 'orderDate', 110),
      col('Supplier', 'supplier', 260),
      col('Supplier GST', 'gstNo', 150),
      col('Total Value', 'value', 120, right: true),
      col('Total CGST', 'cgst', 110, right: true),
      col('Total SGST', 'sgst', 110, right: true),
      col('Total IGST', 'igst', 110, right: true),
      col('Total GST', 'gst', 110, right: true),
      col('Grand Total', 'grandTotal', 130, right: true),
      col('GRN No', 'grnNo', 130),
      col('Type', 'type', 130),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Invoice Receipt')),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: rows.isEmpty
            ? const Center(child: Text('No GRs yet. Invoices appear here as GRs are created.'))
            : PlutoGrid(
                // New grid when the underlying data changes.
                key: ValueKey(Object.hash(identityHashCode(grns),
                    identityHashCode(suppliers), identityHashCode(customers),
                    identityHashCode(requests), identityHashCode(saleOrders))),
                columns: columns,
                rows: rows,
                onLoaded: (e) => e.stateManager.setShowColumnFilter(true),
                configuration: PlutoGridConfigurations.darkMode(),
              ),
      ),
    );
  }
}
