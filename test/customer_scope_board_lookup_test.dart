import 'package:flutter_test/flutter_test.dart';
import 'package:mpt_ims/sales/data/models/sale_order.dart';
import 'package:mpt_ims/stores/data/models/store_inward.dart';
import 'package:mpt_ims/stocks/presentation/state/customer_scope_stock_maintenance_provider.dart';

void main() {
  test('matches the BOP job number before a sale-order board number', () {
    final saleOrders = [
      _saleOrder(
          jobNo: ' JOB-42 ', boardNo: 'BOARD-42', customer: 'Customer A'),
      _saleOrder(jobNo: 'JOB-99', boardNo: 'JOB-42', customer: 'Customer B'),
    ];

    expect(customerForBoard(saleOrders, 'JOB-42'), 'Customer A');
  });

  test('matches an existing sale-order board number as a fallback', () {
    final saleOrders = [
      _saleOrder(
          jobNo: 'JOB-42', boardNo: ' BOARD-42 ', customer: 'Customer A'),
    ];

    expect(customerForBoard(saleOrders, 'BOARD-42'), 'Customer A');
  });

  test('includes manually received Customer Scope GR jobs without a BOP', () {
    final grns = [
      _customerScopeGR(
        materialCode: 'MAT-1',
        customerName: 'Customer A',
        jobNo: ' JOB-42 ',
        acceptedQty: 4,
      ),
    ];

    expect(
      customerScopeJobCustomersFromGRs(grns, ' MAT-1 '),
      {
        'JOB-42': {'Customer A'}
      },
    );
  });

  test('only includes accepted, matching-material, non-General GR jobs', () {
    final grns = [
      _customerScopeGR(
        materialCode: 'MAT-1',
        customerName: 'Customer A',
        jobNo: 'JOB-42',
        acceptedQty: 0,
      ),
      _customerScopeGR(
        materialCode: 'MAT-2',
        customerName: 'Customer A',
        jobNo: 'JOB-43',
        acceptedQty: 3,
      ),
      _customerScopeGR(
        materialCode: 'MAT-1',
        customerName: 'Customer B',
        jobNo: 'JOB-44',
        acceptedQty: 3,
      ),
      _customerScopeGR(
        materialCode: 'MAT-1',
        customerName: 'Customer A',
        jobNo: 'General',
        acceptedQty: 3,
      ),
      _customerScopeGR(
        materialCode: 'MAT-1',
        customerName: 'Customer A',
        jobNo: 'JOB-45',
        acceptedQty: 3,
        isCustomerScope: false,
      ),
    ];

    expect(
      customerScopeJobCustomersFromGRs(grns, 'MAT-1'),
      {
        'JOB-44': {'Customer B'}
      },
    );
  });
}

StoreInward _customerScopeGR({
  required String materialCode,
  required String customerName,
  required String jobNo,
  required double acceptedQty,
  bool isCustomerScope = true,
}) {
  return StoreInward(
    grnNo: 'GR-1',
    grnDate: '',
    supplierName: customerName,
    poNo: '',
    poDate: '',
    invoiceNo: '',
    invoiceDate: '',
    invoiceAmount: 0,
    receivedBy: '',
    checkedBy: '',
    isCustomerScope: isCustomerScope,
    customerName: customerName,
    items: [
      InwardItem(
        materialCode: materialCode,
        materialDescription: '',
        unit: '',
        orderedQty: 0,
        receivedQty: acceptedQty,
        acceptedQty: acceptedQty,
        rejectedQty: 0,
        costPerUnit: '0',
        prJobNumbers: {
          'PR-1': {'PR-1': jobNo},
        },
      ),
    ],
  );
}

SaleOrder _saleOrder({
  required String jobNo,
  required String boardNo,
  required String customer,
}) {
  return SaleOrder(
    orderNo: 'ORDER-1',
    orderDate: '',
    customerName: customer,
    boardNo: boardNo,
    jobStartDate: '',
    targetDate: '',
    jobNo: jobNo,
  );
}
