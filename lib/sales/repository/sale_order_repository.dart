import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/sales/data/models/sale_order.dart';

/// Sale orders in Firestore collection 'saleOrders', keyed by order number.
class SaleOrderRepository extends FirestoreRepository<SaleOrder> {
  SaleOrderRepository(Box<SaleOrder> box) : super(box, 'saleOrders');

  @override
  String idOf(SaleOrder order) => order.orderNo;

  @override
  Map<String, dynamic> toMap(SaleOrder order) => {
        'orderNo': order.orderNo,
        'orderDate': order.orderDate,
        'customerName': order.customerName,
        'boardNo': order.boardNo,
        'jobStartDate': order.jobStartDate,
        'targetDate': order.targetDate,
        'endDate': order.endDate,
        'jobNo': order.jobNo,
        'planningStartDate': order.planningStartDate,
        'planningEndDate': order.planningEndDate,
        'actualStartDate': order.actualStartDate,
        'customerRequirementDate': order.customerRequirementDate,
        'customerCommitmentDate': order.customerCommitmentDate,
        'actualCustomerDeliveryDate': order.actualCustomerDeliveryDate,
        'jobStatus': order.jobStatus,
        'jobNotes': order.jobNotes,
        'isCustomerFreeIssueAvailable': order.isCustomerFreeIssueAvailable,
        'customerPoNo': order.customerPoNo,
        'customerPoDate': order.customerPoDate,
        'finalBillValue': order.finalBillValue,
      };

  @override
  SaleOrder fromMap(Map<String, dynamic> map) => SaleOrder(
        orderNo: map['orderNo'] ?? '',
        orderDate: map['orderDate'] ?? '',
        customerName: map['customerName'] ?? '',
        boardNo: map['boardNo'] ?? '',
        jobStartDate: map['jobStartDate'] ?? '',
        targetDate: map['targetDate'] ?? '',
        endDate: map['endDate'],
        jobNo: map['jobNo'] ?? '',
        planningStartDate: map['planningStartDate'],
        planningEndDate: map['planningEndDate'],
        actualStartDate: map['actualStartDate'],
        customerRequirementDate: map['customerRequirementDate'],
        customerCommitmentDate: map['customerCommitmentDate'],
        actualCustomerDeliveryDate: map['actualCustomerDeliveryDate'],
        jobStatus: map['jobStatus'],
        jobNotes: map['jobNotes'],
        isCustomerFreeIssueAvailable: map['isCustomerFreeIssueAvailable'],
        customerPoNo: map['customerPoNo'],
        customerPoDate: map['customerPoDate'],
        finalBillValue: map['finalBillValue'],
      );
}
