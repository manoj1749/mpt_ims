// ignore_for_file: avoid_print

import 'package:hive/hive.dart';
import 'package:mpt_ims/stores/data/models/material_request.dart';
import 'package:mpt_ims/stores/data/models/material_request_item.dart';
import 'package:mpt_ims/accounts/data/models/supplier.dart';
import 'package:mpt_ims/design/data/models/material_item.dart';
import 'package:mpt_ims/accounts/data/models/customer.dart';
import 'package:mpt_ims/purchase/data/models/purchase_order.dart';
import 'package:mpt_ims/purchase/data/models/po_item.dart';
import 'package:mpt_ims/stores/data/models/store_inward.dart';
import 'package:mpt_ims/planning/data/models/purchase_request.dart';
import 'package:mpt_ims/planning/data/models/pr_item.dart';
import 'package:mpt_ims/design/data/models/vendor_material_rate.dart';
import 'package:mpt_ims/quality/data/models/quality_inspection.dart';
import 'package:mpt_ims/design/data/models/category_parameter_mapping.dart';
import 'package:mpt_ims/sales/data/models/sale_order.dart';
import 'package:mpt_ims/design/data/models/category.dart';
import 'package:mpt_ims/design/data/models/sub_category.dart';
import 'package:mpt_ims/quality/data/models/quality.dart';
import 'package:mpt_ims/design/data/models/universal_parameter.dart';
import 'package:mpt_ims/hr/data/models/employee.dart';
import 'package:mpt_ims/stocks/data/models/stock_maintenance.dart';
import 'package:mpt_ims/stores/data/models/material_issue.dart';
import 'package:mpt_ims/stores/data/models/material_issue_item.dart';
import 'package:mpt_ims/stores/data/models/delivery_challan.dart';
import 'package:mpt_ims/accounts/data/models/state.dart';
import 'package:mpt_ims/accounts/data/models/gst.dart';
import 'package:mpt_ims/design/data/models/inventory_classification.dart';
import 'package:mpt_ims/design/data/models/customer_scope_material_issue_master.dart';
import 'package:mpt_ims/stocks/data/models/customer_scope_stock_maintenance.dart';
import 'package:mpt_ims/accounts/data/models/payment_terms.dart';
import 'package:mpt_ims/design/data/models/material_rating_rule.dart';
import 'package:mpt_ims/accounts/data/models/service_master.dart';
import 'package:mpt_ims/accounts/data/models/service_name.dart';
import 'package:mpt_ims/accounts/data/models/service_type.dart';
import 'package:mpt_ims/planning/data/models/bill_of_preparation.dart';
import 'package:mpt_ims/planning/data/models/job_order_request.dart';

bool _adaptersRegistered = false;
const int _currentHiveSchemaVersion = 13;

Future<void> initializeHive() async {
  // Register adapters only once to prevent duplicate registration errors
  if (!_adaptersRegistered) {
    Hive.registerAdapter(SupplierAdapter());
    Hive.registerAdapter(MaterialItemAdapter());
    Hive.registerAdapter(CustomerAdapter());
    Hive.registerAdapter(PurchaseOrderAdapter());
    Hive.registerAdapter(POItemAdapter());
    Hive.registerAdapter(AmendmentEntryAdapter());
    Hive.registerAdapter(StoreInwardAdapter());
    Hive.registerAdapter(InwardItemAdapter());
    Hive.registerAdapter(PurchaseRequestAdapter());
    Hive.registerAdapter(PRItemAdapter());
    Hive.registerAdapter(VendorMaterialRateAdapter());
    Hive.registerAdapter(QualityInspectionAdapter());
    Hive.registerAdapter(InspectionItemAdapter());
    Hive.registerAdapter(QualityParameterAdapter());
    Hive.registerAdapter(InspectionPOQuantityAdapter());
    Hive.registerAdapter(InspectionGRNQuantityAdapter());
    Hive.registerAdapter(CategoryParameterMappingAdapter());
    Hive.registerAdapter(SaleOrderAdapter());
    Hive.registerAdapter(CategoryAdapter());
    Hive.registerAdapter(SubCategoryAdapter());
    Hive.registerAdapter(QualityAdapter());
    Hive.registerAdapter(UniversalParameterAdapter());
    Hive.registerAdapter(EmployeeAdapter());
    Hive.registerAdapter(InspectionQuantityStatusAdapter());
    Hive.registerAdapter(ItemPRDetailsAdapter());

    // Register stock maintenance adapters
    Hive.registerAdapter(StockMaintenanceAdapter());
    Hive.registerAdapter(StockGRNDetailsAdapter());
    Hive.registerAdapter(StockPODetailsAdapter());
    Hive.registerAdapter(StockPRDetailsAdapter());
    Hive.registerAdapter(StockJobDetailsAdapter());
    Hive.registerAdapter(StockVendorDetailsAdapter());
    Hive.registerAdapter(StockTransferHistoryEntryAdapter());
    Hive.registerAdapter(MaterialRequestAdapter());
    Hive.registerAdapter(MaterialRequestItemAdapter());
    Hive.registerAdapter(MaterialIssueAdapter());
    Hive.registerAdapter(MaterialIssueItemAdapter());
    Hive.registerAdapter(ItemMRDetailsAdapter());

    // Register delivery challan adapters
    Hive.registerAdapter(DeliveryChallanAdapter());
    Hive.registerAdapter(DeliveryChallanItemAdapter());

    // Register state and GST adapters
    Hive.registerAdapter(StateModelAdapter());
    Hive.registerAdapter(GSTModelAdapter());
    Hive.registerAdapter(InventoryClassificationAdapter());
    Hive.registerAdapter(CustomerScopeMaterialIssueMasterAdapter());

    // Register customer scope stock maintenance adapters
    Hive.registerAdapter(CustomerScopeStockMaintenanceAdapter());
    Hive.registerAdapter(CustomerScopeGRNDetailsAdapter());
    Hive.registerAdapter(CustomerScopeJobDetailsAdapter());

    // Register payment terms adapter
    Hive.registerAdapter(PaymentTermsAdapter());
    Hive.registerAdapter(RatingRangeAdapter());
    Hive.registerAdapter(MaterialRatingRuleAdapter());

    Hive.registerAdapter(ServiceMasterAdapter());
    Hive.registerAdapter(ServiceNameAdapter());
    Hive.registerAdapter(ServiceTypeAdapter());

    // Register Bill of Preparation adapters
    Hive.registerAdapter(BillOfPreparationAdapter());
    Hive.registerAdapter(CktTypeAdapter());
    Hive.registerAdapter(MaterialCktTypeAdapter());
    Hive.registerAdapter(BopMaterialAdapter());

    Hive.registerAdapter(JobOrderRequestAdapter());

    _adaptersRegistered = true;
  }

  // Then open boxes
  await Future.wait([
    Hive.openBox<Supplier>('suppliers'),
    Hive.openBox<Supplier>('service_suppliers'),
    Hive.openBox<MaterialItem>('materials'),
    Hive.openBox<Customer>('customers'),
    Hive.openBox<PurchaseOrder>('purchaseOrders'),
    Hive.openBox<StoreInward>('store_inwards'),
    Hive.openBox<PurchaseRequest>('purchaseRequests'),
    Hive.openBox<VendorMaterialRate>('vendorMaterialRates'),
    Hive.openBox<QualityInspection>('qualityInspections'),
    Hive.openBox<CategoryParameterMapping>('categoryParameterMappings'),
    Hive.openBox<SaleOrder>('saleOrders'),
    Hive.openBox<Category>('categories'),
    Hive.openBox<SubCategory>('subCategories'),
    Hive.openBox<Quality>('qualities'),
    Hive.openBox<UniversalParameter>('universalParameters'),
    Hive.openBox<Employee>('employees'),
    Hive.openBox<StockMaintenance>('stock_maintenance'),
    Hive.openBox<MaterialRequest>('material_requests'),
    Hive.openBox<MaterialIssue>('material_issues'),
    Hive.openBox<DeliveryChallan>('delivery_challans'),
    Hive.openBox<StateModel>('states'),
    Hive.openBox<GSTModel>('gst'),
    Hive.openBox<InventoryClassification>('inventory_classifications'),
    Hive.openBox<CustomerScopeMaterialIssueMaster>(
        'customer_scope_material_issue_masters'),
    Hive.openBox<CustomerScopeStockMaintenance>(
        'customer_scope_stock_maintenance'),
    Hive.openBox<PaymentTerms>('paymentTerms'),
    Hive.openBox<MaterialRatingRule>('materialRatingRules'),
    Hive.openBox<ServiceMaster>('serviceMasters'),
    Hive.openBox<ServiceName>('serviceNames'),
    Hive.openBox<ServiceType>('serviceTypes'),
    Hive.openBox<BillOfPreparation>('billOfPreparations'),
    Hive.openBox<JobOrderRequest>('job_order_requests'),
    Hive.openBox('ui_settings'),
  ]);
}

Future<void> clearIncompatibleData() async {
  final schemaBox = await Hive.openBox('schemaVersion');
  final storedVersion = schemaBox.get('version');
  if (storedVersion is int && storedVersion >= _currentHiveSchemaVersion) {
    return;
  }

  await schemaBox.close();

  try {
    // Clear cached models only when the stored Hive schema is outdated.
    await Future.wait([
      Hive.deleteBoxFromDisk('customers'),
      Hive.deleteBoxFromDisk('employees'),
      Hive.deleteBoxFromDisk('materials'),
      Hive.deleteBoxFromDisk('purchaseOrders'),
      Hive.deleteBoxFromDisk('purchaseRequests'),
      Hive.deleteBoxFromDisk('store_inwards'),
      Hive.deleteBoxFromDisk('suppliers'),
      Hive.deleteBoxFromDisk('service_suppliers'),
      Hive.deleteBoxFromDisk('vendorMaterialRates'),
      Hive.deleteBoxFromDisk('qualityInspections'),
      Hive.deleteBoxFromDisk('categoryParameterMappings'),
      Hive.deleteBoxFromDisk('saleOrders'),
      Hive.deleteBoxFromDisk('categories'),
      Hive.deleteBoxFromDisk('subCategories'),
      Hive.deleteBoxFromDisk('qualities'),
      Hive.deleteBoxFromDisk('universal_parameters'),
      Hive.deleteBoxFromDisk('universalParameters'),
      Hive.deleteBoxFromDisk('stock_maintenance'),
      Hive.deleteBoxFromDisk('material_requests'),
      Hive.deleteBoxFromDisk('material_issues'),
      Hive.deleteBoxFromDisk('delivery_challans'),
      Hive.deleteBoxFromDisk('states'),
      Hive.deleteBoxFromDisk('gst'),
      Hive.deleteBoxFromDisk('inventory_classifications'),
      Hive.deleteBoxFromDisk('customer_scope_material_issue_masters'),
      Hive.deleteBoxFromDisk('customer_scope_stock_maintenance'),
      Hive.deleteBoxFromDisk('paymentTerms'),
      Hive.deleteBoxFromDisk('materialRatingRules'),
      Hive.deleteBoxFromDisk('serviceMasters'),
      Hive.deleteBoxFromDisk('serviceNames'),
      Hive.deleteBoxFromDisk('serviceTypes'),
      Hive.deleteBoxFromDisk('billOfPreparations'),
      Hive.deleteBoxFromDisk('job_order_requests'),
      // Intentionally do NOT delete 'ui_settings' so UI preferences persist
    ]);

    // Create and initialize schema version box
    final box = await Hive.openBox('schemaVersion');
    await box.put('version', _currentHiveSchemaVersion);
  } catch (e) {
    print('Error clearing incompatible data: $e');
    rethrow;
  }
}
