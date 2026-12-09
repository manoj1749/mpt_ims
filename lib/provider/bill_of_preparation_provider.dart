import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/bill_of_preparation.dart';
import 'base_provider.dart';
import 'purchase_order.dart';
import 'purchase_request_provider.dart';

/// PR numbers a BOP generates when saved (see AddBillOfPreparationPage).
List<String> bopGeneratedPrNos(BillOfPreparation bop) => [
      'BOP-${bop.jobNo}-${bop.createdDate}',
      'CFI-BOP-${bop.jobNo}-${bop.createdDate}',
    ];

/// A BOP is locked (no edit, no delete) once any PO uses its generated PR or
/// orders anything for its board. Returns why, or null when editable.
String? bopLockReason(WidgetRef ref, BillOfPreparation bop) {
  final prNos = bopGeneratedPrNos(bop).toSet();
  final board = bop.jobNo.trim();
  for (final po in ref.read(purchaseOrderListProvider)) {
    for (final item in po.items) {
      for (final entry in item.prDetails.entries) {
        if (prNos.contains(entry.key) || entry.value.jobNo.trim() == board) {
          return 'PO ${po.poNo} has already been placed for board $board, so '
              'this BOP can no longer be edited or deleted. To change the job, '
              'transfer its stock to General or another board first.';
        }
      }
    }
  }
  return null;
}

bool _prHasPo(WidgetRef ref, String prNo) => ref
    .read(purchaseOrderListProvider)
    .any((po) => po.items.any((i) => i.prDetails.containsKey(prNo)));

/// Deletes BOP-generated PRs whose BOP no longer exists and that no PO uses.
/// Returns the leftover PR numbers that were kept because a PO references
/// them. PRs dated today are skipped: on another machine the new BOP may not
/// have synced yet, so its fresh PR would wrongly look orphaned.
Future<List<String>> cleanUpOrphanBopPrs(WidgetRef ref) async {
  final live = {
    for (final bop in ref.read(billOfPreparationProvider))
      ...bopGeneratedPrNos(bop),
  };
  final today = DateTime.now().toString().split(' ').first;
  final prNotifier = ref.read(purchaseRequestListProvider.notifier);
  final keptWithPo = <String>[];
  for (final pr in [...ref.read(purchaseRequestListProvider)]) {
    final generated =
        pr.prNo.startsWith('BOP-') || pr.prNo.startsWith('CFI-BOP-');
    if (!generated || live.contains(pr.prNo) || pr.prNo.endsWith(today)) {
      continue;
    }
    if (_prHasPo(ref, pr.prNo)) {
      keptWithPo.add(pr.prNo);
    } else {
      await prNotifier.delete(pr);
    }
  }
  return keptWithPo;
}

final billOfPreparationBoxProvider = Provider<Box<BillOfPreparation>>((ref) {
  throw UnimplementedError();
});

final billOfPreparationProvider =
    StateNotifierProvider<BillOfPreparationNotifier, List<BillOfPreparation>>(
  (ref) => BillOfPreparationNotifier(ref.watch(billOfPreparationBoxProvider)),
);

class BillOfPreparationNotifier extends BaseProvider<BillOfPreparation> {
  BillOfPreparationNotifier(Box<BillOfPreparation> box) : super(box, 'billOfPreparations');
  
  @override
  String getModelId(BillOfPreparation bop) {
    return '${bop.jobNo}_${bop.createdDate}'; // Unique identifier
  }

  @override
  Map<String, dynamic> modelToMap(BillOfPreparation bop) {
    return {
      'jobNo': bop.jobNo,
      'createdDate': bop.createdDate,
      'cktTypes': bop.cktTypes.map((ckt) => {
        'name': ckt.name,
        'quantity': ckt.quantity,
      }).toList(),
      'materials': bop.materials.map((mat) => {
        'materialCode': mat.materialCode,
        'materialDescription': mat.materialDescription,
        'materialSource': mat.materialSource,
        'cktTypes': mat.cktTypes.map((ckt) => {
          'cktTypeName': ckt.cktTypeName,
          'cktTypeQuantity': ckt.cktTypeQuantity,
          'materialQuantity': ckt.materialQuantity,
        }).toList(),
      }).toList(),
      'finalValue': bop.finalValue,
    };
  }

  @override
  BillOfPreparation mapToModel(Map<String, dynamic> map) {
    final cktTypesList = (map['cktTypes'] as List<dynamic>?)
        ?.map((ckt) => CktType(
              name: ckt['name'] ?? '',
              quantity: (ckt['quantity'] ?? 0).toDouble(),
            ))
        .toList() ?? <CktType>[];
        
    final materialsList = (map['materials'] as List<dynamic>?)
        ?.map((mat) {
          final cktTypesList = (mat['cktTypes'] as List<dynamic>?)
              ?.map((ckt) => MaterialCktType(
                    cktTypeName: ckt['cktTypeName'] ?? '',
                    cktTypeQuantity: (ckt['cktTypeQuantity'] ?? 0).toDouble(),
                    materialQuantity: (ckt['materialQuantity'] ?? 0).toDouble(),
                  ))
              .toList() ?? <MaterialCktType>[];
          
          return BopMaterial(
            materialCode: mat['materialCode'] ?? '',
            materialDescription: mat['materialDescription'] ?? '',
            materialSource: mat['materialSource'] ?? 'material_master',
            cktTypes: cktTypesList,
          );
        })
        .toList() ?? <BopMaterial>[];

    return BillOfPreparation(
      jobNo: map['jobNo'] ?? '',
      createdDate: map['createdDate'] ?? '',
      cktTypes: cktTypesList,
      materials: materialsList,
      finalValue: (map['finalValue'] ?? 0).toDouble(),
    );
  }

  Future<void> addBillOfPreparation(BillOfPreparation bop, WidgetRef ref) async {
    await add(bop);
  }

  Future<void> updateBillOfPreparation(int index, BillOfPreparation bop, WidgetRef ref) async {
    await update(bop);
  }

  Future<void> deleteBillOfPreparation(BillOfPreparation bop, WidgetRef ref) async {
    await delete(bop);
    // Its generated PRs go too, so they stop appearing in PO creation.
    // A PR a PO already uses is kept (that PO still needs it).
    final prNotifier = ref.read(purchaseRequestListProvider.notifier);
    for (final prNo in bopGeneratedPrNos(bop)) {
      final pr = ref
          .read(purchaseRequestListProvider)
          .where((r) => r.prNo == prNo)
          .firstOrNull;
      if (pr != null && !_prHasPo(ref, prNo)) await prNotifier.delete(pr);
    }
  }
}
