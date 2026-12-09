import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/stores/data/models/delivery_challan.dart';

class DeliveryChallanRepository extends FirestoreRepository<DeliveryChallan> {
  DeliveryChallanRepository(Box<DeliveryChallan> box)
      : super(box, 'delivery_challans');

  @override
  String idOf(DeliveryChallan dc) => dc.dcNo;

  @override
  Map<String, dynamic> toMap(DeliveryChallan dc) {
    return {
      'dcNo': dc.dcNo,
      'dcDate': dc.dcDate,
      'vendorName': dc.vendorName,
      'vendorEmail': dc.vendorEmail,
      'vendorGstin': dc.vendorGstin,
      'dcType': dc.dcType,
      'internalFlow': dc.internalFlow,
      'fromVendor': dc.fromVendor,
      'toVendor': dc.toVendor,
      'items': dc.items
          .map((item) => {
                'materialCode': item.materialCode,
                'materialDescription': item.materialDescription,
                'unit': item.unit,
                'quantity': item.quantity,
                'jobNo': item.jobNo,
                'prNo': item.prNo,
                'price': item.price,
                'materialSource': item.materialSource,
              })
          .toList(),
      'isReturnable': dc.isReturnable,
      'note': dc.note,
      'invoiceNumber': dc.invoiceNumber,
      'invoiceAmount': dc.invoiceAmount,
      'paymentStatus': dc.paymentStatus,
      'jobOrderNumber': dc.jobOrderNumber,
      'inspectionNumber': dc.inspectionNumber,
      'grnNumber': dc.grnNumber,
      'rejectionReason': dc.rejectionReason,
      'debitNoteNumber': dc.debitNoteNumber,
      'siteAddress': dc.siteAddress,
      'expectedReturnDate': dc.expectedReturnDate,
      'returnStatus': dc.returnStatus,
      'closesJob': dc.closesJob,
    };
  }

  @override
  DeliveryChallan fromMap(Map<String, dynamic> map) {
    return DeliveryChallan(
      dcNo: map['dcNo'] ?? '',
      dcDate: map['dcDate'] ?? '',
      vendorName: map['vendorName'] ?? '',
      vendorEmail: map['vendorEmail'],
      vendorGstin: map['vendorGstin'],
      items: (map['items'] as List<dynamic>? ?? [])
          .map((item) => DeliveryChallanItem(
                materialCode: item['materialCode'] ?? '',
                materialDescription: item['materialDescription'] ?? '',
                unit: item['unit'] ?? '',
                quantity: (item['quantity'] as num?)?.toDouble() ?? 0.0,
                jobNo: item['jobNo'],
                prNo: item['prNo'],
                price: (item['price'] as num?)?.toDouble() ?? 0.0,
                materialSource: item['materialSource'] ?? 'material_master',
              ))
          .toList(),
      isReturnable: map['isReturnable'] ?? false,
      note: map['note'],
      dcType: map['dcType'] ?? 'regular',
      internalFlow: map['internalFlow'] ?? 'outward',
      fromVendor: map['fromVendor'],
      toVendor: map['toVendor'],
      invoiceNumber: map['invoiceNumber'],
      invoiceAmount: (map['invoiceAmount'] as num?)?.toDouble(),
      paymentStatus: map['paymentStatus'],
      jobOrderNumber: map['jobOrderNumber'],
      inspectionNumber: map['inspectionNumber'],
      grnNumber: map['grnNumber'],
      rejectionReason: map['rejectionReason'],
      debitNoteNumber: map['debitNoteNumber'],
      siteAddress: map['siteAddress'],
      expectedReturnDate: map['expectedReturnDate'],
      returnStatus: map['returnStatus'],
      closesJob: map['closesJob'] ?? false,
    );
  }
}
