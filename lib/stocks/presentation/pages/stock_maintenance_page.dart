// ignore_for_file: use_build_context_synchronously, unnecessary_type_check, avoid_print

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/stocks/data/models/stock_maintenance.dart';
import 'package:mpt_ims/stocks/presentation/state/stock_maintenance_provider.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:mpt_ims/shared/widgets/pluto_grid_configuration.dart';

class StockMaintenancePage extends ConsumerStatefulWidget {
  const StockMaintenancePage({super.key});

  @override
  StockMaintenancePageState createState() => StockMaintenancePageState();
}

class StockMaintenancePageState extends ConsumerState<StockMaintenancePage> {
  PlutoGridStateManager? stateManager;
  
  // Search functionality
  String _searchMode = 'all'; // 'all', 'part', 'description', 'supplier'
  final TextEditingController _searchController = TextEditingController();
  String get _searchQuery => _searchController.text.trim();

  String _selectedStatus = 'All';
  double? _fromQty;
  double? _toQty;
  TextEditingController? _fromQtyController;
  TextEditingController? _toQtyController;

  int _gridRebuildToken = 0;
  Timer? _refreshDebounce;

  @override
  void initState() {
    super.initState();

    _fromQtyController = TextEditingController(text: _fromQty?.toString() ?? '');
    _toQtyController = TextEditingController(text: _toQty?.toString() ?? '');

    _fromQtyController!.addListener(() {
      final value = _fromQtyController!.text;
      _fromQty = value.isEmpty ? null : double.tryParse(value);
      _scheduleGridRefresh();
    });

    _toQtyController!.addListener(() {
      final value = _toQtyController!.text;
      _toQty = value.isEmpty ? null : double.tryParse(value);
      _scheduleGridRefresh();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (Hive.isBoxOpen('stock_maintenance')) {
        final box = Hive.box<StockMaintenance>('stock_maintenance');
        print('==== ALL StockMaintenance in stock_maintenance box ====');
        for (var stock in box.values) {
          print(stock.toString());
        }
        print('==== END StockMaintenance ====');
      } else {
        print('stock_maintenance box not open yet');
      }
    });
  }

  @override
  void dispose() {
    _refreshDebounce?.cancel();
    _fromQtyController?.dispose();
    _toQtyController?.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _scheduleGridRefresh() {
    _refreshDebounce?.cancel();
    _refreshDebounce = Timer(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      setState(() {
        _gridRebuildToken++;
      });
    });
  }

  List<StockMaintenance> _applyAllFilters(List<StockMaintenance> allStocks) {
    Iterable<StockMaintenance> result = allStocks;

    // Text search (case-insensitive substring) for the selected mode
    final query = _searchQuery.toLowerCase();
    if (_searchMode != 'all' && query.isNotEmpty) {
      result = result.where((s) {
        switch (_searchMode) {
          case 'part':
            return s.materialCode.toLowerCase().contains(query);
          case 'description':
            return s.materialDescription.toLowerCase().contains(query);
          case 'supplier':
            return s.vendorDetails.values
                .any((v) => v.vendorName.toLowerCase().contains(query));
          default:
            return true;
        }
      });
    }

    // Status-like filter
    switch (_selectedStatus) {
      case 'Low Stock':
        result = result.where((s) => s.currentStock > 0 && s.currentStock <= 10);
        break;
      case 'Zero Stock':
        result = result.where((s) => s.currentStock == 0);
        break;
      case 'Under Inspection':
        result = result.where((s) => s.stockUnderInspection > 0);
        break;
      case 'All':
      default:
        break;
    }

    // Qty filter (Current/Available stock)
    if (_fromQty != null || _toQty != null) {
      result = result.where((s) {
        final qty = s.currentStock;
        if (_fromQty != null && qty < _fromQty!) return false;
        if (_toQty != null && qty > _toQty!) return false;
        return true;
      });
    }

    return result.toList();
  }

  Widget _buildSearchBar(int resultCount) {
    const modes = ['all', 'part', 'description', 'supplier'];
    const hints = {
      'part': 'Type part number',
      'description': 'Type description',
      'supplier': 'Type supplier name',
    };

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[900],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search mode selector
          Row(
            children: [
              const Text('Search Mode:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(width: 16),
              ToggleButtons(
                isSelected: modes.map((m) => _searchMode == m).toList(),
                onPressed: (index) {
                  setState(() {
                    _searchMode = modes[index];
                    _searchController.clear();
                  });
                },
                children: const [
                  Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('All')),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Part Number')),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Description')),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Supplier')),
                ],
                borderColor: Colors.grey[600],
                selectedBorderColor: Colors.blue,
                selectedColor: Colors.white,
                fillColor: Colors.blue[900],
                color: Colors.grey[300],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Search input
          if (_searchMode != 'all') ...[
            TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: hints[_searchMode],
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white),
                        onPressed: () => setState(_searchController.clear),
                        tooltip: 'Clear search',
                      ),
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: BorderSide(color: Colors.grey[600]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: const BorderSide(color: Colors.blue),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
          // Results summary
          if (_searchMode != 'all' && _searchQuery.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Found $resultCount result${resultCount != 1 ? 's' : ''} for "$_searchQuery"',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],

          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Status Filter',
                    labelStyle: TextStyle(color: Colors.grey[300]),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    fillColor: Colors.grey[800],
                    filled: true,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  style: const TextStyle(color: Colors.white),
                  dropdownColor: Colors.grey[800],
                  value: _selectedStatus,
                  items: ['All', 'Low Stock', 'Zero Stock', 'Under Inspection']
                      .map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(s,
                                style: const TextStyle(color: Colors.white)),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _selectedStatus = value);
                    _scheduleGridRefresh();
                  },
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 140,
                child: TextFormField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'From Qty',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Color(0xFF424242),
                    labelStyle: TextStyle(color: Colors.white),
                  ),
                  style: const TextStyle(color: Colors.white),
                  controller: _fromQtyController,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 140,
                child: TextFormField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'To Qty',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Color(0xFF424242),
                    labelStyle: TextStyle(color: Colors.white),
                  ),
                  style: const TextStyle(color: Colors.white),
                  controller: _toQtyController,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<PlutoRow> _buildRows(List<StockMaintenance> stocks) {
    return stocks.map((stock) {
      // Use the stock's current values which are already net of issued quantities
      double currentStock = stock.currentStock;
      double totalStock = stock.totalStock;

      return PlutoRow(
        cells: {
          'materialCode': PlutoCell(value: stock.materialCode),
          'description': PlutoCell(value: stock.materialDescription),
          'currentStock': PlutoCell(value: currentStock),
          'underInspection': PlutoCell(value: stock.calculatedUnderInspection),
          'totalStock': PlutoCell(value: totalStock),
          'unit': PlutoCell(value: stock.unit),
          'location': PlutoCell(value: stock.storageLocation),
          'rack': PlutoCell(value: stock.rackNumber),
          'stockValue': PlutoCell(
              value: currentStock > 0 ? currentStock * stock.averageRate : 0),
          'avgRate': PlutoCell(value: stock.averageRate),
          'actions': PlutoCell(value: stock),
        },
      );
    }).toList();
  }

  List<PlutoColumn> _getColumns() {
    if (_searchMode == 'supplier' && _searchQuery.isNotEmpty) {
      // When searching by supplier, show part numbers
      return [
        PlutoColumn(
          title: 'Part Number',
          field: 'materialCode',
          type: PlutoColumnType.text(),
          width: 150,
          titleTextAlign: PlutoColumnTextAlign.center,
          textAlign: PlutoColumnTextAlign.center,
          enableEditingMode: false,
        ),
        PlutoColumn(
          title: 'Description',
          field: 'description',
          type: PlutoColumnType.text(),
          width: 250,
          titleTextAlign: PlutoColumnTextAlign.center,
          textAlign: PlutoColumnTextAlign.left,
          enableEditingMode: false,
        ),
        PlutoColumn(
          title: 'Available Stock',
          field: 'currentStock',
          type: PlutoColumnType.number(),
          width: 120,
          titleTextAlign: PlutoColumnTextAlign.center,
          textAlign: PlutoColumnTextAlign.right,
          enableEditingMode: false,
        ),
        PlutoColumn(
          title: 'Unit',
          field: 'unit',
          type: PlutoColumnType.text(),
          width: 80,
          titleTextAlign: PlutoColumnTextAlign.center,
          textAlign: PlutoColumnTextAlign.center,
          enableEditingMode: false,
        ),
        PlutoColumn(
          title: 'Actions',
          field: 'actions',
          type: PlutoColumnType.text(),
          width: 100,
          enableEditingMode: false,
          renderer: (rendererContext) {
            final materialCode = rendererContext.row.cells['materialCode']!.value as String;
            return IconButton(
              icon: const Icon(Icons.info_outline, size: 20),
              onPressed: () => _showStockDetails(context, materialCode),
              color: Colors.blue,
              tooltip: 'View Stock Details',
              constraints: const BoxConstraints(
                minWidth: 32,
                minHeight: 32,
              ),
            );
          },
        ),
      ];
    }

    // Default columns for other search modes
    return [
      PlutoColumn(
        title: 'Material Code',
        field: 'materialCode',
        type: PlutoColumnType.text(),
        width: 120,
        titleTextAlign: PlutoColumnTextAlign.center,
        textAlign: PlutoColumnTextAlign.center,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Description',
        field: 'description',
        type: PlutoColumnType.text(),
        width: 200,
        titleTextAlign: PlutoColumnTextAlign.center,
        textAlign: PlutoColumnTextAlign.left,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Current Stock',
        field: 'currentStock',
        type: PlutoColumnType.number(),
        width: 120,
        titleTextAlign: PlutoColumnTextAlign.center,
        textAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Under Inspection',
        field: 'underInspection',
        type: PlutoColumnType.number(),
        width: 120,
        titleTextAlign: PlutoColumnTextAlign.center,
        textAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Total Stock',
        field: 'totalStock',
        type: PlutoColumnType.number(),
        width: 120,
        titleTextAlign: PlutoColumnTextAlign.center,
        textAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Unit',
        field: 'unit',
        type: PlutoColumnType.text(),
        width: 80,
        titleTextAlign: PlutoColumnTextAlign.center,
        textAlign: PlutoColumnTextAlign.center,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Location',
        field: 'location',
        type: PlutoColumnType.text(),
        width: 120,
        titleTextAlign: PlutoColumnTextAlign.center,
        textAlign: PlutoColumnTextAlign.center,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Rack',
        field: 'rack',
        type: PlutoColumnType.text(),
        width: 100,
        titleTextAlign: PlutoColumnTextAlign.center,
        textAlign: PlutoColumnTextAlign.center,
        enableEditingMode: false,
      ),
      PlutoColumn(
        title: 'Stock Value',
        field: 'stockValue',
        type: PlutoColumnType.text(),
        width: 120,
        titleTextAlign: PlutoColumnTextAlign.center,
        textAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
        formatter: (value) {
          if (value == null || value == 0) return '₹0.00';
          return '₹${value.toStringAsFixed(2)}';
        },
      ),
      PlutoColumn(
        title: 'Avg. Rate',
        field: 'avgRate',
        type: PlutoColumnType.text(),
        width: 120,
        titleTextAlign: PlutoColumnTextAlign.center,
        textAlign: PlutoColumnTextAlign.right,
        enableEditingMode: false,
        formatter: (value) {
          if (value == null || value == 0) return '₹0.00';
          return '₹${value.toStringAsFixed(2)}';
        },
      ),
      PlutoColumn(
        title: 'Actions',
        field: 'actions',
        type: PlutoColumnType.text(),
        width: 200,
        enableEditingMode: false,
        renderer: (rendererContext) {
          final stock = rendererContext.row.cells['actions']!.value as StockMaintenance;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.info_outline, size: 20),
                onPressed: () => _showStockDetails(context, stock.materialCode),
                color: Colors.blue,
                tooltip: 'View Details',
                constraints: const BoxConstraints(
                  minWidth: 32,
                  minHeight: 32,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: () => _editLocation(stock),
                color: Colors.green,
                tooltip: 'Edit Location',
                constraints: const BoxConstraints(
                  minWidth: 32,
                  minHeight: 32,
                ),
              ),
            ],
          );
        },
      ),
    ];
  }

  void _showStockDetails(BuildContext context, String materialCode) {
    final stock = ref
        .read(stockMaintenanceProvider.notifier)
        .getStockForMaterial(materialCode);
    if (stock == null) return;

    if (_searchMode == 'supplier' && _searchQuery.isNotEmpty) {
      // For supplier search, show part number details with stock price by job number
      _showSupplierPartDetails(context, stock);
    } else {
      // For part number search or all, show regular stock details
      showDialog(
        context: context,
        builder: (context) => Dialog(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.8,
            height: MediaQuery.of(context).size.height * 0.8,
            padding: const EdgeInsets.all(16.0),
            child: StockDetailsView(stock: stock, searchMode: _searchMode, searchQuery: _searchQuery),
          ),
        ),
      );
    }
  }

  void _showSupplierPartDetails(BuildContext context, StockMaintenance stock) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.6,
          height: MediaQuery.of(context).size.height * 0.6,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Stock Details for ${stock.materialDescription}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Text('Part Number: ${stock.materialCode}', style: Theme.of(context).textTheme.titleMedium),
              Text(
                  'Supplier: ${stock.vendorDetails.values.map((v) => v.vendorName).where((n) => n.toLowerCase().contains(_searchQuery.toLowerCase())).toSet().join(', ')}',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 16),
              Expanded(
                child: _buildStockPriceByJobNumber(stock),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.bottomRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStockPriceByJobNumber(StockMaintenance stock) {
    // Group stock by job number and show prices
    Map<String, Map<String, dynamic>> jobStockData = {};

    // Calculate stock distribution by job
    for (var prEntry in stock.prDetails.entries) {
      final pr = prEntry.value;
      final jobNo = pr.jobNo.isEmpty ? 'General' : pr.jobNo;

      if (!jobStockData.containsKey(jobNo)) {
        jobStockData[jobNo] = {
          'received': 0.0,
          'issued': 0.0,
          'available': 0.0,
          'averageRate': 0.0,
          'totalValue': 0.0,
        };
      }

      jobStockData[jobNo]!['received'] = (jobStockData[jobNo]!['received'] as double) + pr.receivedQuantity;
      jobStockData[jobNo]!['issued'] = (jobStockData[jobNo]!['issued'] as double) + pr.issuedQuantity;
      jobStockData[jobNo]!['available'] = jobStockData[jobNo]!['received'] - jobStockData[jobNo]!['issued'];
    }

    // Calculate average rates for each job
    for (var jobNo in jobStockData.keys) {
      double totalValue = 0.0;
      double totalQty = 0.0;

      // Find rates from GRN details
      for (var grnEntry in stock.grnDetails.entries) {
        final grn = grnEntry.value;
        // Check if this GRN is associated with the job
        bool isForJob = false;
        for (var poEntry in stock.poDetails.entries) {
          if (poEntry.value.receivedQuantities.containsKey(grnEntry.key)) {
            final prQtys = poEntry.value.receivedQuantities[grnEntry.key]!;
            for (var prNo in prQtys.keys) {
              final prDetail = stock.prDetails[prNo];
              if (prDetail != null) {
                final prJobNo = prDetail.jobNo.isEmpty ? 'General' : prDetail.jobNo;
                if (prJobNo == jobNo) {
                  isForJob = true;
                  final qty = prQtys[prNo]!;
                  totalValue += qty * grn.rate;
                  totalQty += qty;
                  break;
                }
              }
            }
            if (isForJob) break;
          }
        }
      }

      if (totalQty > 0) {
        jobStockData[jobNo]!['averageRate'] = totalValue / totalQty;
        jobStockData[jobNo]!['totalValue'] = jobStockData[jobNo]!['available'] * (totalValue / totalQty);
      }
    }

    return ListView(
      children: jobStockData.entries.map((entry) {
        final jobNo = entry.key;
        final data = entry.value;
        final available = data['available'] as double;
        final avgRate = data['averageRate'] as double;
        final totalValue = data['totalValue'] as double;

        if (available <= 0) return const SizedBox.shrink();

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Job Number: $jobNo', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Available Stock: ${available.toStringAsFixed(2)} ${stock.unit}'),
                    Text('Average Rate: ₹${avgRate.toStringAsFixed(2)}'),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Total Value: ₹${totalValue.toStringAsFixed(2)}', 
                     style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _editLocation(StockMaintenance stock) async {
    final locationController =
        TextEditingController(text: stock.storageLocation);
    final rackController = TextEditingController(text: stock.rackNumber);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Location - ${stock.materialDescription}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: locationController,
              decoration: const InputDecoration(labelText: 'Storage Location'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: rackController,
              decoration: const InputDecoration(labelText: 'Rack Number'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await ref
                  .read(stockMaintenanceProvider.notifier)
                  .updateStockLocation(
                    stock.materialCode,
                    locationController.text,
                    rackController.text,
                  );
              Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Filter the live provider data on every build so results never go stale.
    final displayStocks = _applyAllFilters(ref.watch(stockMaintenanceProvider));
    final columns = _getColumns();
    final rows = _buildRows(displayStocks);
    // PlutoGrid ignores new rows unless its key changes, so key it on the
    // visible content (and column set) as well as the manual refresh token.
    final gridKey = Object.hash(
      _gridRebuildToken,
      columns.length,
      Object.hashAll(rows.expand((r) => r.cells.entries
          .where((e) => e.key != 'actions')
          .map((e) => e.value.value))),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock Maintenance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              try {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(
                    child: CircularProgressIndicator(),
                  ),
                );

                await ref.read(stockMaintenanceProvider.notifier).refresh();

                if (mounted) {
                  Navigator.pop(context); // close loading
                }

                if (!mounted) return;

                _scheduleGridRefresh();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Refreshed from server'),
                    backgroundColor: Colors.grey[850],
                    duration: const Duration(seconds: 1),
                  ),
                );
              } catch (e) {
                if (mounted) {
                  Navigator.pop(context); // close loading if open
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Refresh failed: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            tooltip: 'Refresh Stock Maintenance',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(displayStocks.length),
          Expanded(
            child: PlutoGrid(
              key: ValueKey(gridKey),
              columns: columns,
              rows: rows,
              onLoaded: (event) => stateManager = event.stateManager,
              configuration: PlutoGridConfigurations.darkMode(),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Total Stock Value: ₹${ref.read(stockMaintenanceProvider.notifier).getTotalStockValue().toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StockDetailsView extends StatefulWidget {
  final StockMaintenance stock;
  final String searchMode;
  final String searchQuery;

  const StockDetailsView({
    super.key, 
    required this.stock, 
    this.searchMode = 'all', 
    this.searchQuery = ''
  });

  @override
  State<StockDetailsView> createState() => _StockDetailsViewState();
}

class _StockDetailsViewState extends State<StockDetailsView> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Stock Details - ${widget.stock.materialDescription}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(
          'Code: ${widget.stock.materialCode} | Unit: ${widget.stock.unit}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDistributionView(),
                const SizedBox(height: 16),
                _buildHistorySections(),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.bottomRight,
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ),
      ],
    );
  }

  String _qty(double value) =>
      '${value.toStringAsFixed(2)} ${widget.stock.unit}';

  /// Stock per job from the PR buckets: the same data that decides available
  /// stock for DCs and transfers, so these numbers match what those allow.
  Widget _buildDistributionView() {
    final stock = widget.stock;
    final byJob = <String, List<MapEntry<String, StockPRDetails>>>{};
    double trackedAvailable = 0.0;
    for (final entry in stock.prDetails.entries) {
      final job = entry.value.jobNo.isEmpty ? 'General' : entry.value.jobNo;
      byJob.putIfAbsent(job, () => []).add(entry);
      trackedAvailable +=
          entry.value.receivedQuantity - entry.value.issuedQuantity;
    }
    // Stock not yet in any bucket (inward DCs, direct GRNs) counts as General,
    // matching StockMaintenanceNotifier.jobWiseAvailability.
    final untracked = stock.currentStock - trackedAvailable;
    final untrackedGeneral = untracked > 0.0000001 ? untracked : 0.0;
    if (untrackedGeneral > 0) byJob.putIfAbsent('General', () => []);

    final jobs = byJob.keys.toList()
      ..sort((a, b) => a == 'General'
          ? -1
          : b == 'General'
              ? 1
              : a.compareTo(b));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Stock Distribution by Job Number',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Current stock: ${_qty(stock.currentStock)}'),
            const Divider(),
            if (jobs.isEmpty)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text('No stock movements recorded.'),
              ),
            for (final job in jobs)
              _buildJobTile(
                  job, byJob[job]!, job == 'General' ? untrackedGeneral : 0.0),
          ],
        ),
      ),
    );
  }

  Widget _buildJobTile(String job,
      List<MapEntry<String, StockPRDetails>> buckets, double untracked) {
    double received = untracked;
    double issued = 0.0;
    for (final bucket in buckets) {
      received += bucket.value.receivedQuantity;
      issued += bucket.value.issuedQuantity;
    }
    return ExpansionTile(
      title: Row(
        children: [
          Expanded(
            child: Text('Job: $job',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Text('Available: ${_qty(received - issued)}'),
        ],
      ),
      subtitle: Text('Received: ${_qty(received)}    Issued: ${_qty(issued)}'),
      childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
      children: [
        if (untracked > 0)
          _bucketRow('Not linked to a PR (inward DCs / direct receipts)',
              null, untracked, 0.0),
        for (final bucket in buckets)
          _bucketRow(_bucketLabel(bucket.key), bucket.value.prDate,
              bucket.value.receivedQuantity, bucket.value.issuedQuantity),
      ],
    );
  }

  String _bucketLabel(String key) {
    if (key.contains('|XFER|')) {
      final origin = key.split('|XFER|').first;
      return origin == 'General'
          ? 'Transfer in from General'
          : 'Transfer in (stock from PR $origin)';
    }
    return key == 'General' ? 'General pool' : 'PR: $key';
  }

  Widget _bucketRow(
      String label, String? date, double received, double issued) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            child: Text(date == null || date.isEmpty ? label : '$label · $date'),
          ),
          Text(
              'Received: ${_qty(received)} | Issued: ${_qty(issued)} | Available: ${_qty(received - issued)}'),
        ],
      ),
    );
  }

  /// Receipt / internal DC history plus the recorded stock transfers.
  Widget _buildHistorySections() {
    final transfers = widget.stock.transferHistory.reversed.toList();
    const heading = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Receipts & Internal DCs', style: heading),
        const SizedBox(height: 8),
        if (widget.stock.grnDetails.isEmpty)
          const Text('No receipts recorded.')
        else
          _buildStockHistoryView(),
        const SizedBox(height: 16),
        const Text('Stock Transfers', style: heading),
        const SizedBox(height: 8),
        if (transfers.isEmpty) const Text('No transfers recorded.'),
        for (final transfer in transfers)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.swap_horiz),
            title: Text(
                '${transfer.fromJobNo} → ${transfer.toJobNo}: ${_qty(transfer.quantity)}'),
            subtitle:
                Text(transfer.dateTime.replaceFirst('T', ' ').split('.').first),
          ),
      ],
    );
  }

  /// Synthetic GRN keys written by internal DCs: IDCIN-<dcNo>-<code>.
  String _grnLabel(String grnNo) {
    final suffix = '-${widget.stock.materialCode}';
    String dcNo(String prefix) {
      final rest = grnNo.substring(prefix.length);
      return rest.endsWith(suffix)
          ? rest.substring(0, rest.length - suffix.length)
          : rest;
    }

    if (grnNo.startsWith('IDCIN-')) return 'Inward DC: ${dcNo('IDCIN-')}';
    if (grnNo.startsWith('IDCOUT-')) return 'Outward DC: ${dcNo('IDCOUT-')}';
    return 'GRN: $grnNo';
  }

  Widget _buildStockHistoryView() {
    // Sort GRNs by date (newest first)
    final sortedGRNs = widget.stock.grnDetails.entries.toList()
      ..sort((a, b) => b.value.grnDate.compareTo(a.value.grnDate));

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sortedGRNs.length,
      itemBuilder: (context, index) {
        final grnEntry = sortedGRNs[index];
        final grn = grnEntry.value;
        final grnNo = grnEntry.key;

        // For each PO, show all PRs for this GRN
        final prRows = <Widget>[];
        widget.stock.poDetails.forEach((poNo, po) {
          if (po.vendorId == grn.vendorId) {
            // Only show PRs from this vendor's PO
            final receivedQtys = po.receivedQuantities[grnNo];
            if (receivedQtys != null) {
              receivedQtys.forEach((prNo, qty) {
                if (qty > 0) {
                  final issuedQty = grn.issuedQuantities[prNo] ?? 0.0;
                  final prDetail = widget.stock.prDetails[prNo];
                  final jobNo = prDetail?.jobNo ?? 'General';
                  final jobDetail = widget.stock.jobDetails[jobNo];

                  prRows.add(
                    Padding(
                      padding: const EdgeInsets.only(
                          left: 16.0, top: 4.0, bottom: 4.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                prNo == 'General'
                                    ? 'General Stock'
                                    : 'PR: $prNo | Job: $jobNo',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              Text(
                                'Received: ${qty.toStringAsFixed(2)} | Issued: ${issuedQty.toStringAsFixed(2)} | Available: ${(qty - issuedQty).toStringAsFixed(2)} ${widget.stock.unit}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          if (jobDetail != null)
                            Padding(
                              padding: const EdgeInsets.only(left: 24.0),
                              child: Text(
                                'Job Details - Allocated: ${jobDetail.allocatedQuantity} | Consumed: ${jobDetail.consumedQuantity}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }
              });
            }
          }
        });

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4.0),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_grnLabel(grnNo)),
                            Text(
                              'Date: ${grn.grnDate}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Text(
                              'Vendor: ${grn.vendorId}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                                'Received: ${grn.receivedQuantity} ${widget.stock.unit}'),
                            if (grn.acceptedQuantity > 0)
                              Text(
                                'Accepted: ${grn.acceptedQuantity} ${widget.stock.unit}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            if (grn.issuedQuantity > 0)
                              Text(
                                'Issued: ${grn.issuedQuantity} ${widget.stock.unit}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            Text(
                              'Available: ${grn.availableQuantity} ${widget.stock.unit}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Divider(),
                  ...prRows,
                ],
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(),
                      Text('Rate: ₹${grn.rate.toStringAsFixed(2)}'),
                      if (grn.acceptedQuantity > 0)
                        Text(
                            'Value: ₹${(grn.acceptedQuantity * grn.rate).toStringAsFixed(2)}'),
                      if (grn.rejectedQuantity > 0)
                        Text(
                            'Rejected: ${grn.rejectedQuantity} ${widget.stock.unit}',
                            style: const TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
