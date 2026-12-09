// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:ui' show PlatformDispatcher;
import 'package:mpt_ims/stores/presentation/state/material_request_provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:mpt_ims/core/data/hive_initializer.dart';
import 'package:mpt_ims/core/utils/app_diagnostic_logger.dart';
import 'package:mpt_ims/home/presentation/pages/app_scaffold.dart';
import 'package:mpt_ims/accounts/data/models/supplier.dart';
import 'package:mpt_ims/design/data/models/material_item.dart';
import 'package:mpt_ims/accounts/data/models/customer.dart';
import 'package:mpt_ims/purchase/data/models/purchase_order.dart';
import 'package:mpt_ims/stores/data/models/store_inward.dart';
import 'package:mpt_ims/planning/data/models/purchase_request.dart';
import 'package:mpt_ims/quality/data/models/quality_inspection.dart';
import 'package:mpt_ims/design/data/models/category_parameter_mapping.dart';
import 'package:mpt_ims/design/data/models/category.dart';
import 'package:mpt_ims/design/data/models/sub_category.dart';
import 'package:mpt_ims/quality/data/models/quality.dart';
import 'package:mpt_ims/hr/data/models/employee.dart';
import 'package:mpt_ims/sales/data/models/sale_order.dart';
import 'package:mpt_ims/design/data/models/universal_parameter.dart';
import 'package:mpt_ims/stocks/data/models/stock_maintenance.dart';
import 'package:mpt_ims/accounts/presentation/state/supplier_provider.dart';
import 'package:mpt_ims/design/presentation/state/material_provider.dart';
import 'package:mpt_ims/accounts/presentation/state/customer_provider.dart';
import 'package:mpt_ims/purchase/presentation/state/purchase_order.dart';
import 'package:mpt_ims/stores/presentation/state/store_inward_provider.dart';
import 'package:mpt_ims/planning/presentation/state/purchase_request_provider.dart';
import 'package:mpt_ims/quality/presentation/state/quality_inspection_provider.dart';
import 'package:mpt_ims/design/presentation/state/category_parameter_provider.dart';
import 'package:mpt_ims/design/presentation/state/category_provider.dart';
import 'package:mpt_ims/design/presentation/state/sub_category_provider.dart';
import 'package:mpt_ims/quality/presentation/state/quality_provider.dart';
import 'package:mpt_ims/hr/presentation/state/employee_provider.dart';
import 'package:mpt_ims/sales/presentation/state/sale_order_provider.dart';
import 'package:mpt_ims/stocks/presentation/state/stock_maintenance_provider.dart';
import 'package:mpt_ims/design/presentation/state/universal_parameter_provider.dart';
import 'package:mpt_ims/stores/presentation/state/material_issue_provider.dart';
import 'package:mpt_ims/accounts/presentation/state/state_provider.dart';
import 'package:mpt_ims/accounts/presentation/state/gst_provider.dart';
import 'package:mpt_ims/design/presentation/state/inventory_classification_provider.dart';
import 'package:mpt_ims/design/presentation/state/customer_scope_material_issue_master_provider.dart';
import 'package:mpt_ims/firebase_options.dart';
import 'package:mpt_ims/core/presentation/pages/login_page.dart';
import 'package:mpt_ims/stores/data/models/material_request.dart';
import 'package:mpt_ims/stores/data/models/material_issue.dart';
import 'package:mpt_ims/accounts/data/models/state.dart';
import 'package:mpt_ims/accounts/data/models/gst.dart';
import 'package:mpt_ims/design/data/models/inventory_classification.dart';
import 'package:mpt_ims/design/data/models/customer_scope_material_issue_master.dart';
import 'package:mpt_ims/stocks/data/models/customer_scope_stock_maintenance.dart';
import 'package:mpt_ims/accounts/data/models/payment_terms.dart';
import 'package:mpt_ims/stocks/presentation/state/customer_scope_stock_maintenance_provider.dart';
import 'package:mpt_ims/accounts/presentation/state/payment_terms_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:mpt_ims/design/data/models/material_rating_rule.dart';
import 'package:mpt_ims/design/presentation/state/material_rating_rule_provider.dart';
import 'package:mpt_ims/accounts/data/models/service_master.dart';
import 'package:mpt_ims/accounts/presentation/state/service_master_provider.dart';
import 'package:mpt_ims/accounts/data/models/service_name.dart';
import 'package:mpt_ims/accounts/data/models/service_type.dart';
import 'package:mpt_ims/accounts/presentation/state/service_name_provider.dart';
import 'package:mpt_ims/accounts/presentation/state/service_type_provider.dart';
import 'package:mpt_ims/accounts/presentation/state/service_supplier_provider.dart';
import 'package:mpt_ims/planning/data/models/bill_of_preparation.dart';
import 'package:mpt_ims/planning/presentation/state/bill_of_preparation_provider.dart';
import 'package:mpt_ims/planning/data/models/job_order_request.dart';
import 'package:mpt_ims/planning/presentation/state/job_order_request_provider.dart';

Future<void> _setupHiveDirectory() async {
  try {
    // Get the application documents directory
    final Directory appDocDir = await getApplicationDocumentsDirectory();

    // Create MPT_IMS/Database folder structure
    final mptImsDirectory = Directory('${appDocDir.path}/MPT_IMS');
    final databaseDirectory = Directory('${mptImsDirectory.path}/Database');

    // Create directories if they don't exist
    if (!await mptImsDirectory.exists()) {
      await mptImsDirectory.create(recursive: true);
    }
    if (!await databaseDirectory.exists()) {
      await databaseDirectory.create(recursive: true);
    }

    // Initialize Hive with custom path
    await Hive.initFlutter(databaseDirectory.path);
    print('Hive initialized at: ${databaseDirectory.path}');
  } catch (e) {
    print('Error setting up Hive directory: $e');
    // Fallback to default initialization
    await Hive.initFlutter();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDiagnosticLogger.initialize();
  AppDiagnosticLogger.write(
      'Application startup; platform=${Platform.operatingSystem}');
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppDiagnosticLogger.write(
        'Flutter framework error: ${details.exceptionAsString()}\n${details.stack}');
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    AppDiagnosticLogger.write('Uncaught platform error: $error\n$stackTrace');
    return false;
  };

  if (kIsWeb) {
    AppDiagnosticLogger.write('Initializing Firebase for web');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.web,
    );
    AppDiagnosticLogger.write('Firebase initialized for web');
    await Hive.initFlutter();
  } else {
    AppDiagnosticLogger.write(
        'Initializing Firebase for ${Platform.operatingSystem}');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AppDiagnosticLogger.write('Firebase initialized');

    // Set up custom Hive directory structure
    await _setupHiveDirectory();
  }

  // Initialize Hive first
  // await Hive.initFlutter();

  // Then clear incompatible data
  AppDiagnosticLogger.write('Checking local Hive schema');
  await clearIncompatibleData();
  AppDiagnosticLogger.write('Local Hive schema check complete');

  // Finally initialize adapters and boxes
  AppDiagnosticLogger.write('Opening local Hive boxes');
  await initializeHive();
  AppDiagnosticLogger.write('Local Hive boxes opened');

  // Get references to boxes for providers
  final supplierBox = Hive.box<Supplier>('suppliers');
  final serviceSupplierBox = Hive.box<Supplier>('service_suppliers');
  final materialBox = Hive.box<MaterialItem>('materials');
  final purchaseRequestBox = Hive.box<PurchaseRequest>('purchaseRequests');
  final purchaseOrderBox = Hive.box<PurchaseOrder>('purchaseOrders');
  final employeeBox = Hive.box<Employee>('employees');
  final customerBox = Hive.box<Customer>('customers');
  final storeInwardBox = Hive.box<StoreInward>('store_inwards');
  final qualityInspectionBox =
      Hive.box<QualityInspection>('qualityInspections');
  final saleOrderBox = Hive.box<SaleOrder>('saleOrders');
  final categoryParameterBox =
      Hive.box<CategoryParameterMapping>('categoryParameterMappings');
  final categoryBox = Hive.box<Category>('categories');
  final subCategoryBox = Hive.box<SubCategory>('subCategories');
  final qualityBox = Hive.box<Quality>('qualities');
  final universalParameterBox =
      Hive.box<UniversalParameter>('universalParameters');
  final stockMaintenanceBox = Hive.box<StockMaintenance>('stock_maintenance');
  final materialRequestBox = Hive.box<MaterialRequest>('material_requests');
  final materialIssueBox = Hive.box<MaterialIssue>('material_issues');
  final stateBox = Hive.box<StateModel>('states');
  final gstBox = Hive.box<GSTModel>('gst');
  final inventoryClassificationBox =
      Hive.box<InventoryClassification>('inventory_classifications');
  final customerScopeMaterialIssueMasterBox =
      Hive.box<CustomerScopeMaterialIssueMaster>(
          'customer_scope_material_issue_masters');
  final customerScopeStockMaintenanceBox =
      Hive.box<CustomerScopeStockMaintenance>(
          'customer_scope_stock_maintenance');
  final paymentTermsBox = Hive.box<PaymentTerms>('paymentTerms');
  final materialRatingRuleBox =
      Hive.box<MaterialRatingRule>('materialRatingRules');
  final serviceMasterBox = Hive.box<ServiceMaster>('serviceMasters');
  final serviceNameBox = Hive.box<ServiceName>('serviceNames');
  final serviceTypeBox = Hive.box<ServiceType>('serviceTypes');
  final billOfPreparationBox =
      Hive.box<BillOfPreparation>('billOfPreparations');
  final jobOrderRequestBox = Hive.box<JobOrderRequest>('job_order_requests');

  final user = FirebaseAuth.instance.currentUser;
  AppDiagnosticLogger.write('Firebase auth user present=${user != null}');

  runApp(
    ProviderScope(
      overrides: [
        supplierBoxProvider.overrideWithValue(supplierBox),
        serviceSupplierBoxProvider.overrideWithValue(serviceSupplierBox),
        materialBoxProvider.overrideWithValue(materialBox),
        customerBoxProvider.overrideWithValue(customerBox),
        purchaseOrderBoxProvider.overrideWithValue(purchaseOrderBox),
        purchaseRequestBoxProvider.overrideWithValue(purchaseRequestBox),
        prPurchaseOrderBoxProvider.overrideWithValue(purchaseOrderBox),
        storeInwardBoxProvider.overrideWithValue(storeInwardBox),
        storeInwardMaterialBoxProvider.overrideWithValue(materialBox),
        qualityInspectionBoxProvider.overrideWithValue(qualityInspectionBox),
        saleOrderBoxProvider.overrideWithValue(saleOrderBox),
        categoryParameterBoxProvider.overrideWithValue(categoryParameterBox),
        categoryBoxProvider.overrideWithValue(categoryBox),
        subCategoryBoxProvider.overrideWithValue(subCategoryBox),
        qualityBoxProvider.overrideWithValue(qualityBox),
        universalParameterBoxProvider.overrideWithValue(universalParameterBox),
        employeeBoxProvider.overrideWithValue(employeeBox),
        stockMaintenanceBoxProvider.overrideWithValue(stockMaintenanceBox),
        materialRequestBoxProvider.overrideWithValue(materialRequestBox),
        materialIssueBoxProvider.overrideWithValue(materialIssueBox),
        stateBoxProvider.overrideWithValue(stateBox),
        gstBoxProvider.overrideWithValue(gstBox),
        inventoryClassificationBoxProvider
            .overrideWithValue(inventoryClassificationBox),
        customerScopeMaterialIssueMasterBoxProvider
            .overrideWithValue(customerScopeMaterialIssueMasterBox),
        customerScopeStockMaintenanceBoxProvider
            .overrideWithValue(customerScopeStockMaintenanceBox),
        paymentTermsBoxProvider.overrideWithValue(paymentTermsBox),
        materialRatingRuleBoxProvider.overrideWithValue(materialRatingRuleBox),
        serviceMasterBoxProvider.overrideWithValue(serviceMasterBox),
        serviceNameBoxProvider.overrideWithValue(serviceNameBox),
        serviceTypeBoxProvider.overrideWithValue(serviceTypeBox),
        billOfPreparationBoxProvider.overrideWithValue(billOfPreparationBox),
        jobOrderRequestBoxProvider.overrideWithValue(jobOrderRequestBox),
      ],
      child: IMSApp(isLoggedIn: user != null),
    ),
  );
  AppDiagnosticLogger.write('Application widget tree started');
}

class IMSApp extends StatelessWidget {
  final bool isLoggedIn;
  const IMSApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return ResponsiveSizer(
      builder: (context, orientation, screenType) {
        return MaterialApp(
          title: 'MPT IMS',
          debugShowCheckedModeBanner: false,
          builder: (context, child) {
            return _GlobalZoomWrapper(child: child ?? const SizedBox.shrink());
          },
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color.fromRGBO(75, 85, 115, 1),
              brightness: Brightness.dark,
            ),
            textSelectionTheme: const TextSelectionThemeData(
              selectionColor: Color(0xFF9E9E9E),
              selectionHandleColor: Color(0xFFBDBDBD),
              cursorColor: Color(0xFFE0E0E0),
            ),
            scaffoldBackgroundColor: const Color.fromRGBO(75, 85, 115, 1),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color.fromRGBO(75, 85, 115, 1),
              foregroundColor: Colors.white,
            ),
            useMaterial3: true,
          ),
          home: isLoggedIn ? const AppScaffold() : const LoginPage(),
        );
      },
    );
  }
}

class _GlobalZoomWrapper extends StatefulWidget {
  final Widget child;
  const _GlobalZoomWrapper({required this.child});

  @override
  State<_GlobalZoomWrapper> createState() => _GlobalZoomWrapperState();
}

class _GlobalZoomWrapperState extends State<_GlobalZoomWrapper> {
  static const _boxName = 'ui_settings';
  static const _zoomKey = 'app_zoom';

  // Excel-ish ranges
  static const double _minZoom = 1.0;
  static const double _maxZoom = 1.75;

  late final Box _box;
  double _zoom = 1.0;
  final ScrollController _hScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _box = Hive.box(_boxName);
    final saved = _box.get(_zoomKey);
    final parsed = saved is num ? saved.toDouble() : 1.0;
    _zoom = parsed.clamp(_minZoom, _maxZoom);
    if (_zoom != parsed) {
      _box.put(_zoomKey, _zoom);
    }
  }

  @override
  void dispose() {
    _hScroll.dispose();
    super.dispose();
  }

  void _setZoom(double value) {
    final next = value.clamp(_minZoom, _maxZoom);
    if (next == _zoom) return;
    setState(() => _zoom = next);
    _box.put(_zoomKey, _zoom);
  }

  bool _isCtrlPressed() {
    final keys = RawKeyboard.instance.keysPressed;
    return keys.contains(LogicalKeyboardKey.controlLeft) ||
        keys.contains(LogicalKeyboardKey.controlRight);
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    if (!_isCtrlPressed()) return;

    // On most mice: scroll up => dy < 0
    final dy = event.scrollDelta.dy;
    final step = 0.05;
    if (dy < 0) {
      _setZoom(_zoom + step);
    } else if (dy > 0) {
      _setZoom(_zoom - step);
    }
  }

  @override
  Widget build(BuildContext context) {
    // When zoomed in, the app becomes larger than the viewport.
    // Wrap in 2D scroll views so users can pan (incl. left/right) without clipping.
    return Listener(
      onPointerSignal: _onPointerSignal,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final baseW = constraints.maxWidth;
          final baseH = constraints.maxHeight;
          final contentW = baseW * _zoom;

          // Put horizontal scrollbar at the top of the viewport (window frame area)
          // so it doesn't require scrolling to the bottom to access.
          return Column(
            children: [
              Expanded(
                child: Scrollbar(
                  controller: _hScroll,
                  thumbVisibility: _zoom > 1.0,
                  scrollbarOrientation: ScrollbarOrientation.bottom,
                  notificationPredicate: (n) =>
                      n.metrics.axis == Axis.horizontal,
                  child: SingleChildScrollView(
                    controller: _hScroll,
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: contentW,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Transform.scale(
                          alignment: Alignment.topLeft,
                          scale: _zoom,
                          child: SizedBox(
                            width: baseW,
                            height: baseH,
                            child: widget.child,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
