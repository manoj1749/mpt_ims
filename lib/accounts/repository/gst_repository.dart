import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/accounts/data/models/gst.dart';

/// GSTModel records in Firestore collection 'gst'.
class GstRepository extends FirestoreRepository<GSTModel> {
  GstRepository(Box<GSTModel> box) : super(box, 'gst');

  @override
  Map<String, dynamic> toMap(GSTModel gst) {
    return {
      'gstCategory': gst.gstCategory,
      'gstRate': gst.gstRate,
      'cgst': gst.cgst,
      'sgst': gst.sgst,
      'igst': gst.igst,
      'description': gst.description,
    };
  }

  @override
  GSTModel fromMap(Map<String, dynamic> map) {
    return GSTModel(
      gstCategory: map['gstCategory'] ?? '',
      gstRate: map['gstRate'] ?? '',
      cgst: map['cgst'] ?? '',
      sgst: map['sgst'] ?? '',
      igst: map['igst'] ?? '',
      description: map['description'] ?? '',
    );
  }

  @override
  String idOf(GSTModel gst) => gst.gstCategory;
}
