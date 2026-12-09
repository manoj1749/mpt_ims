import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:mpt_ims/planning/data/models/bill_of_preparation.dart';
import 'package:mpt_ims/planning/presentation/state/bill_of_preparation_provider.dart';
import 'package:mpt_ims/purchase/presentation/state/purchase_order.dart';
import 'package:mpt_ims/planning/presentation/state/purchase_request_provider.dart';
import 'package:mpt_ims/shared/widgets/pluto_grid_configuration.dart';
import 'package:mpt_ims/planning/presentation/pages/add_bill_of_preparation_page.dart';
import 'package:mpt_ims/planning/presentation/pages/bop_material_details_page.dart';

class BillOfPreparationListPage extends ConsumerStatefulWidget {
  const BillOfPreparationListPage({super.key});

  @override
  ConsumerState<BillOfPreparationListPage> createState() =>
      _BillOfPreparationListPageState();
}

class _BillOfPreparationListPageState
    extends ConsumerState<BillOfPreparationListPage> {
  PlutoGridStateManager? stateManager;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cleanUpLeftoverPrs());
  }

  /// True (after telling the user why) when a PO already locks this BOP.
  bool _blockIfLocked(BillOfPreparation bop) {
    final reason = bopLockReason(ref, bop);
    if (reason == null) return false;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('BOP is locked'),
        content: Text(reason),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    return true;
  }

  /// Removes PRs left behind by BOPs deleted before deletion cleaned them up.
  Future<void> _cleanUpLeftoverPrs() async {
    // Wait for the first live load of each list (no extra reads).
    await Future.wait([
      ref.read(billOfPreparationProvider.notifier).loadData(),
      ref.read(purchaseRequestListProvider.notifier).loadData(),
      ref.read(purchaseOrderListProvider.notifier).loadData(),
    ]);
    if (!mounted) return;
    final kept = await cleanUpOrphanBopPrs(ref);
    if (!mounted || kept.isEmpty) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leftover BOP PRs kept for review'),
        content: SingleChildScrollView(
          child: Text(
            'These PRs belong to BOPs that no longer exist, but a PO uses them, '
            'so they were not deleted:\n\n${kept.join('\n')}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  List<PlutoColumn> _buildBasicColumns() {
    return [
      PlutoColumn(
        title: 'S.No',
        field: 'serialNo',
        type: PlutoColumnType.number(),
        width: 60,
        backgroundColor: Colors.grey[850],
        titleTextAlign: PlutoColumnTextAlign.center,
        textAlign: PlutoColumnTextAlign.center,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Job Number',
        field: 'jobNo',
        type: PlutoColumnType.text(),
        width: 200,
        enableEditingMode: false,
        renderer: (rendererContext) {
          return InkWell(
            onTap: () {
              final index = rendererContext.row.cells['index']!.value as int;
              final bop = ref.read(billOfPreparationProvider)[index];
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BopMaterialDetailsPage(bop: bop),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  const Icon(
                    Icons.open_in_new,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      rendererContext.cell.value.toString(),
                      style: const TextStyle(
                        color: Colors.white,
    
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Created Date',
        field: 'createdDate',
        type: PlutoColumnType.text(),
        width: 120,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Final Quantity',
        field: 'finalValue',
        type: PlutoColumnType.number(format: '#,##0.00'),
        width: 120,
        enableEditingMode: false,
        textAlign: PlutoColumnTextAlign.right,
      ),
      PlutoColumn(
        title: 'Actions',
        field: 'actions',
        type: PlutoColumnType.text(),
        width: 120,
        enableEditingMode: false,
        renderer: (rendererContext) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onTap: () {
                  final index = rendererContext.row.cells['index']!.value as int;
                  final bop = ref.read(billOfPreparationProvider)[index];
                  if (_blockIfLocked(bop)) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddBillOfPreparationPage(
                        existingBop: bop,
                        index: index,
                      ),
                    ),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.all(4.0),
                  child: Icon(Icons.edit, color: Colors.blue, size: 18),
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: () {
                  final index = rendererContext.row.cells['index']!.value as int;
                  final bop = ref.read(billOfPreparationProvider)[index];
                  if (_blockIfLocked(bop)) return;
                  _showDeleteDialog(bop);
                },
                child: const Padding(
                  padding: EdgeInsets.all(4.0),
                  child: Icon(Icons.delete, color: Colors.red, size: 18),
                ),
              ),
            ],
          );
        },
      ),
    ];
  }

  void _showDeleteDialog(BillOfPreparation bop) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Bill of Preparation'),
        content: Text('Are you sure you want to delete the Bill of Preparation for ${bop.jobNo}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(billOfPreparationProvider.notifier).deleteBillOfPreparation(bop, ref);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  List<PlutoRow> _getRows(List<BillOfPreparation> bops) {
    return bops.asMap().entries.map((entry) {
      final index = entry.key;
      final bop = entry.value;
      
      final Map<String, PlutoCell> cells = {
        'serialNo': PlutoCell(value: index + 1),
        'index': PlutoCell(value: index),
        'jobNo': PlutoCell(value: bop.jobNo),
        'createdDate': PlutoCell(value: bop.createdDate),
        'finalValue': PlutoCell(value: bop.finalValue.toStringAsFixed(2)),
        'actions': PlutoCell(value: ''),
      };
      
      return PlutoRow(cells: cells);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final bops = ref.watch(billOfPreparationProvider);
    
    // Use only basic columns (no CKT type columns)
    final columns = _buildBasicColumns();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bill of Preparation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddBillOfPreparationPage(
                    existingBop: null,
                    index: null,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: bops.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No Bill of Preparations Found',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Create your first Bill of Preparation using the + button above',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          : PlutoGrid(
              key: ValueKey(bops.length), // Force rebuild when data changes
              columns: columns,
              rows: _getRows(bops),
              onLoaded: (PlutoGridOnLoadedEvent event) {
                stateManager = event.stateManager;
                // Apply grid configuration
                stateManager?.setShowColumnFilter(true);
                stateManager?.setSelectingMode(PlutoGridSelectingMode.none);
              },
              configuration: PlutoGridConfigurations.darkMode(),
              onChanged: (PlutoGridOnChangedEvent event) {
                // Handle any grid changes if needed
              },
            ),
    );
  }
}
