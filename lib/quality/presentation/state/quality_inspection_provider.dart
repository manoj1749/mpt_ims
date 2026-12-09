// ignore_for_file: avoid_print

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:mpt_ims/quality/data/models/quality_inspection.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/quality/repository/quality_inspection_repository.dart';
import 'package:mpt_ims/stocks/presentation/state/stock_maintenance_provider.dart';
import 'package:mpt_ims/stocks/presentation/state/customer_scope_stock_maintenance_provider.dart';
import 'package:mpt_ims/stores/presentation/state/store_inward_provider.dart';
import 'package:mpt_ims/stores/data/models/store_inward.dart';

final qualityInspectionBoxProvider = Provider<Box<QualityInspection>>((ref) {
  throw UnimplementedError();
});

final qualityInspectionProvider =
    StateNotifierProvider<QualityInspectionNotifier, List<QualityInspection>>(
  (ref) {
    final box = ref.watch(qualityInspectionBoxProvider);
    final stockMaintenance = ref.watch(stockMaintenanceProvider.notifier);
    final customerScopeStockMaintenance = ref.watch(customerScopeStockMaintenanceProvider.notifier);
    final storeInward = ref.watch(storeInwardProvider.notifier);
    return QualityInspectionNotifier(box, stockMaintenance, customerScopeStockMaintenance, storeInward);
  },
);

class QualityInspectionNotifier extends BaseProvider<QualityInspection> {
  final StockMaintenanceNotifier stockMaintenance;
  final CustomerScopeStockMaintenanceNotifier customerScopeStockMaintenance;
  final StoreInwardNotifier storeInward;

  QualityInspectionNotifier(
      Box<QualityInspection> box, this.stockMaintenance, this.customerScopeStockMaintenance, this.storeInward)
      : super(QualityInspectionRepository(box));

  @override
  Future<bool> delete(QualityInspection inspection) async {
    // Quality Inspections cannot be deleted once created
    return false;
  }

  // Backward compatibility methods
  Future<void> loadInspections() => loadData();
  
  Future<void> addInspection(QualityInspection inspection) async {
    await add(inspection);
    // Auto-update supplier rating after adding inspection
    _updateSupplierRatingAfterInspection(inspection);
  }
  
  Future<void> updateInspection(QualityInspection inspection) async {
    await update(inspection);
    // Auto-update supplier rating after updating inspection
    _updateSupplierRatingAfterInspection(inspection);
  }
  
  Future<bool> deleteInspection(QualityInspection inspection) =>
      delete(inspection);
  
  // Helper method to update supplier rating after inspection
  void _updateSupplierRatingAfterInspection(QualityInspection inspection) {
    // Note: This method cannot directly call SupplierRatingService.updateSupplierRating
    // because it needs a WidgetRef which is not available in the provider.
    // The rating update should be triggered from the UI after saving an inspection.
    print('Inspection saved for supplier: ${inspection.supplierName}');
    print('Remember to call SupplierRatingService.updateSupplierRating() from the UI');
  }

  // Search and filter methods
  List<QualityInspection> searchInspections(String query) {
    return search(
        query,
        (inspection, query) =>
            inspection.inspectionNo.toLowerCase().contains(query) ||
            inspection.supplierName.toLowerCase().contains(query) ||
            inspection.poNo.toLowerCase().contains(query) ||
            inspection.grnNo.toLowerCase().contains(query));
  }

  List<QualityInspection> getInspectionsByStatus(String status) {
    return state.where((inspection) => inspection.status == status).toList();
  }

  List<QualityInspection> getInspectionsBySupplier(String supplierName) {
    return state
        .where((inspection) =>
            inspection.supplierName.toLowerCase() == supplierName.toLowerCase())
        .toList();
  }

  List<QualityInspection> getInspectionsByDateRange(
      DateTime startDate, DateTime endDate) {
    return state.where((inspection) {
      try {
        final inspectionDate =
            DateFormat('dd/MM/yyyy').parse(inspection.inspectionDate);
        return inspectionDate
                .isAfter(startDate.subtract(const Duration(days: 1))) &&
            inspectionDate.isBefore(endDate.add(const Duration(days: 1)));
    } catch (e) {
        return false;
    }
    }).toList();
  }

  QualityInspection? getInspectionByNo(String inspectionNo) {
    try {
      return state
          .firstWhere((inspection) => inspection.inspectionNo == inspectionNo);
    } catch (e) {
      return null;
    }
  }

  // Inspection number generation
  String generateInspectionNumber() {
    final now = DateTime.now();
    final year = now.year.toString().substring(2);
    final month = now.month.toString().padLeft(2, '0');

    // Find existing inspections for current month
    final existingInspections = state.where((inspection) {
      return inspection.inspectionNo.startsWith('QI$year$month');
    }).toList();

    final nextNumber = existingInspections.length + 1;
    return 'QI$year$month${nextNumber.toString().padLeft(3, '0')}';
  }

  // Status management
  List<QualityInspection> getPendingInspections() {
    return state.where((inspection) => inspection.status == 'Pending').toList();
  }

  List<QualityInspection> getApprovedInspections() {
    return state
        .where((inspection) => inspection.status == 'Approved')
        .toList();
  }

  List<QualityInspection> getRejectedInspections() {
    return state
        .where((inspection) => inspection.status == 'Rejected')
        .toList();
  }

  // CAPA management
  List<QualityInspection> getInspectionsRequiringCapa() {
    return state.where((inspection) => inspection.requiresCapa).toList();
  }

  List<QualityInspection> getCapaByStatus(String capaStatus) {
    return state
        .where((inspection) => inspection.capaStatus == capaStatus)
        .toList();
  }

  // Analytics methods
  Map<String, int> getInspectionStatusStats() {
    final stats = <String, int>{};
    for (var inspection in state) {
      stats[inspection.status] = (stats[inspection.status] ?? 0) + 1;
    }
    return stats;
  }

  Map<String, int> getSupplierRejectionStats() {
    final stats = <String, int>{};
    for (var inspection in state) {
      if (inspection.status == 'Rejected') {
        stats[inspection.supplierName] =
            (stats[inspection.supplierName] ?? 0) + 1;
      }
    }
    return stats;
  }

  Map<String, double> getMaterialRejectionRates() {
    final totalInspections = <String, int>{};
    final rejectedInspections = <String, int>{};

    for (var inspection in state) {
      for (var item in inspection.items) {
        totalInspections[item.materialCode] =
            (totalInspections[item.materialCode] ?? 0) + 1;
        if (item.usageDecision == 'Rejected') {
          rejectedInspections[item.materialCode] =
              (rejectedInspections[item.materialCode] ?? 0) + 1;
        }
      }
    }

    final rejectionRates = <String, double>{};
    for (var materialCode in totalInspections.keys) {
      final total = totalInspections[materialCode]!;
      final rejected = rejectedInspections[materialCode] ?? 0;
      rejectionRates[materialCode] = (rejected / total) * 100;
    }

    return rejectionRates;
  }

  // Validation methods
  List<String> validateInspection(QualityInspection inspection) {
    final errors = <String>[];

    // Check if inspection number already exists
    if (state.any((existingInspection) =>
        existingInspection.inspectionNo == inspection.inspectionNo)) {
      errors.add('Inspection number ${inspection.inspectionNo} already exists');
    }

    // Check if all items have valid quantities
    for (var item in inspection.items) {
      if (item.receivedQty <= 0) {
        errors.add('Invalid received quantity for ${item.materialDescription}');
      }
      if (item.acceptedQty + item.rejectedQty > item.receivedQty) {
        errors.add(
            'Total inspected quantity exceeds received quantity for ${item.materialDescription}');
      }
    }

    return errors;
  }

  // Override add method to ensure proper stock updates
  @override
  Future<void> add(QualityInspection inspection) async {
    try {
      print('\n=== Adding Quality Inspection ${inspection.inspectionNo} ===');

      // Set parameter validation timestamp for new inspections
      if (inspection.status.startsWith('Completed')) {
        inspection.parameterValidationTimestamp = DateTime.now().toIso8601String();
        print('DEBUG: Set parameterValidationTimestamp for completed inspection: ${inspection.parameterValidationTimestamp}');
      }

      // Call parent add method first to save the inspection
      await super.add(inspection);

      // Update stock maintenance after inspection is saved
      await updateStockAfterInspection(inspection);

      // Update GRN status
      await storeInward.updateGRNStatus(inspection.grnNo);

      print('Successfully added inspection and updated related systems');
    } catch (e) {
      print('Error adding inspection: $e');
      rethrow;
    }
  }

  // Stock integration methods
  Future<void> updateStockAfterInspection(QualityInspection inspection) async {
    try {
      print('Updating stock after inspection: ${inspection.inspectionNo}');
      
      // Get the GRN to check if it's customer scope
      final grn = storeInward.state.firstWhere(
        (g) => g.grnNo == inspection.grnNo,
        orElse: () => StoreInward(
          grnNo: '',
          grnDate: '',
          supplierName: '',
          poNo: '',
          poDate: '',
          invoiceNo: '',
          invoiceDate: '',
          invoiceAmount: 0.0,
          receivedBy: '',
          checkedBy: '',
          items: [],
        ),
      );
      
      // Update appropriate stock maintenance based on GRN type
      if (grn.isCustomerScope) {
        await customerScopeStockMaintenance.updateStockFromInspection(inspection, grn.customerId);
      } else {
        await stockMaintenance.updateStockFromInspection(inspection);
      }
      
      print('Stock updated successfully for inspection: ${inspection.inspectionNo}');
    } catch (e) {
      print('Error updating stock after inspection: $e');
      rethrow;
    }
  }

  // Update inspection status method for backward compatibility
  Future<void> updateInspectionStatus(
      String inspectionNo, String newStatus) async {
    final inspection = getInspectionByNo(inspectionNo);
    if (inspection != null) {
      inspection.status = newStatus;
      
      // Set parameter validation timestamp when inspection is completed (any completed variant)
      if (newStatus.startsWith('Completed')) {
        inspection.parameterValidationTimestamp = DateTime.now().toIso8601String();
      }
      
      await update(inspection);
    }
  }

  Future<void> processInspectionApproval(String inspectionNo) async {
    final inspection = getInspectionByNo(inspectionNo);
    if (inspection != null) {
      final updatedInspection = inspection.copyWith(status: 'Approved');
      await update(updatedInspection);
      await updateStockAfterInspection(updatedInspection);
    }
  }

  Future<void> processInspectionRejection(
      String inspectionNo, String reason) async {
    final inspection = getInspectionByNo(inspectionNo);
    if (inspection != null) {
      final updatedInspection = inspection.copyWith(
        status: 'Rejected',
        capaStatus: inspection.requiresCapa ? 'Pending' : 'Not Required',
      );
      await update(updatedInspection);
    }
  }
}
