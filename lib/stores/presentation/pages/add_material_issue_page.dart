// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member, unused_local_variable, use_build_context_synchronously, avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:mpt_ims/design/data/models/material_item.dart';
import 'package:mpt_ims/stores/data/models/material_request.dart';
import 'package:mpt_ims/stores/data/models/material_request_item.dart';
import 'package:mpt_ims/stores/data/models/material_issue.dart';
import 'package:mpt_ims/stores/data/models/material_issue_item.dart';
import 'package:mpt_ims/stocks/data/models/stock_maintenance.dart';
import 'package:mpt_ims/design/presentation/state/material_provider.dart';
import 'package:mpt_ims/stores/presentation/state/material_request_provider.dart';
import 'package:mpt_ims/stores/presentation/state/material_issue_provider.dart';
import 'package:mpt_ims/stocks/presentation/state/stock_maintenance_provider.dart';
import 'package:mpt_ims/stocks/presentation/state/customer_scope_stock_maintenance_provider.dart';
import 'package:mpt_ims/sales/presentation/state/sale_order_provider.dart';
import 'package:mpt_ims/shared/widgets/select_jobs_dialog.dart';
import 'package:mpt_ims/stores/presentation/pages/stock_transfer_page.dart';
import 'dart:math' as math;

class AddMaterialIssuePage extends ConsumerStatefulWidget {
  final MaterialIssue? existingIssue;
  final int? index;

  /// MR lines (mrNo, materialCode) to pre-tick, from the Pending Requests tab.
  final List<(String, String)>? initialMrLines;

  /// Direct (no-MR) lines draw on the board customer's customer scope stock
  /// instead of purchased job stock.
  final bool customerScope;

  const AddMaterialIssuePage({
    super.key,
    this.existingIssue,
    this.index,
    this.initialMrLines,
    this.customerScope = false,
  });

  @override
  ConsumerState<AddMaterialIssuePage> createState() =>
      _AddMaterialIssuePageState();
}

class _AddMaterialIssuePageState extends ConsumerState<AddMaterialIssuePage> {
  final _formKey = GlobalKey<FormState>();
  List<String> selectedJobs = ['All'];
  List<MaterialIssueItem> issueItems = [];
  // Track selected MRs with a map of composite key (materialCode_mrNo) -> bool
  final Map<String, bool> selectedMRs = {};
  // Track quantity controllers with composite key
  final Map<String, TextEditingController> qtyControllers = {};
  String? selectedVendor;
  final _vendorSearchController = TextEditingController();

  // Store Job Numbers from MRs
  Set<String> jobNumbers = {};

  // Store materials with their MR items and parent MR - no merging
  List<(MaterialItem, MaterialRequestItem, MaterialRequest)> materialMRItems =
      [];

  // Get unique job numbers from MRs
  Set<String> _getUniqueJobNumbers() {
    final Set<String> jobNos = {'All'}; // Include 'All' as default option
    final materialRequests = ref
        .read(materialRequestListProvider)
        .where((mr) => mr.status != 'Completed' && mr.status != 'Issued')
        .toList();

    for (var mr in materialRequests) {
      if (mr.jobNo != null && mr.jobNo!.isNotEmpty) {
        jobNos.add(mr.jobNo!);
      }
    }
    jobNos.add('General'); // Add General option
    return jobNos;
  }

  // Get unique vendors from materials
  List<String> _getUniqueVendors() {
    final Set<String> vendors = {'All'};
    final materials = ref.read(materialListProvider);

    for (var material in materials) {
      final vendorName = material.getPreferredVendorName();
      if (vendorName.isNotEmpty) {
        vendors.add(vendorName);
      }
    }

    return vendors.toList()..sort();
  }

  @override
  void initState() {
    super.initState();
    // Load material requests and stock maintenance when page is opened
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        // Load stock maintenance first to get PR data
        await ref.read(stockMaintenanceProvider.notifier).loadStock();
        // Then load material requests
        await ref.read(materialRequestProvider.notifier).loadMaterialRequests();

        if (widget.existingIssue != null) {
          // Initialize MR quantities and selected MRs from existing issue items
          for (var item in widget.existingIssue!.items) {
            for (var mrDetail in item.mrDetails.entries) {
              final key = '${item.materialCode}_${mrDetail.key}';
              selectedMRs[key] = true;
              qtyControllers[key] = TextEditingController(
                  text: item.issuedQuantities[mrDetail.key]?.toString() ?? '0');
              // Also restore PR selection
              final prNo = item.prMapping[mrDetail.key];
              if (prNo != null && prNo.isNotEmpty) {
                selectedPRs[key] = prNo;
              }
            }
          }

          setState(() {
            issueItems =
                List<MaterialIssueItem>.from(widget.existingIssue!.items);
          });
        }

        // Force refresh material requests to get latest status
        await ref.read(materialRequestProvider.notifier).loadData();

        // Initialize material MR items
        final allMaterialRequests = ref.read(materialRequestListProvider);
        print('\n=== Debug: All Material Requests ===');
        for (var mr in allMaterialRequests) {
          print('MR: ${mr.issueNo}, Status: ${mr.status}, Job: ${mr.jobNo}');
        }

        final materialRequests = allMaterialRequests
            .where((mr) => mr.status != 'Completed' && mr.status != 'Issued')
            .toList();
        print('\n=== Debug: Filtered Material Requests ===');
        for (var mr in materialRequests) {
          print(
              'Filtered MR: ${mr.issueNo}, Status: ${mr.status}, Job: ${mr.jobNo}');
        }
        _updateMaterialMRItems(materialRequests);

        // Pre-tick the lines chosen on the Material Issue list (only those
        // still pending appear in materialMRItems).
        final initial = widget.initialMrLines ?? const [];
        if (initial.isNotEmpty && mounted) {
          setState(() {
            for (final (material, mrItem, mr) in materialMRItems) {
              if (initial.contains((mr.issueNo, mrItem.materialCode))) {
                selectedMRs['${material.partNo}_${mr.issueNo}'] = true;
              }
            }
          });
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error loading data: $e')),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    // Dispose all quantity controllers
    for (var controller in qtyControllers.values) {
      controller.dispose();
    }
    for (final line in directLines) {
      line.dispose();
    }
    _vendorSearchController.dispose();
    super.dispose();
  }

  MaterialIssueItem _createIssueItem(MaterialItem material,
      List<(MaterialRequestItem, MaterialRequest)> mrItems) {
    final Map<String, double> issuedQuantities = {};
    final Map<String, ItemMRDetails> mrDetails = {};
    final Map<String, String> prMapping = {}; // Add PR mapping
    double totalQty = 0.0;

    print('\n=== Creating Material Issue Item ===');
    print('Material: ${material.partNo} - ${material.description}');

    for (var (mrItem, mr) in mrItems) {
      final key = '${material.partNo}_${mr.issueNo}';
      if (selectedMRs[key] == true && selectedPRs[key] != null) {
        final qty = double.tryParse(qtyControllers[key]!.text) ?? 0.0;
        if (qty > 0) {
          final jobNo = mr.jobNo ?? 'General';
          print(
              '  MR: ${mr.issueNo}, Job No: $jobNo, PR: ${selectedPRs[key]}, Quantity: $qty');

          mrDetails[mr.issueNo] = ItemMRDetails(
            mrNo: mr.issueNo,
            jobNo: jobNo,
            quantity: qty,
            prNo: selectedPRs[key], // Add PR number
          );
          issuedQuantities[mr.issueNo] = qty;
          prMapping[mr.issueNo] = selectedPRs[key]!; // Store PR mapping
          totalQty += qty;
        }
      }
    }

    print('  Total Quantity: $totalQty');
    print('  PR Mapping: $prMapping');

    return MaterialIssueItem(
      materialCode: material.partNo,
      materialDescription: material.description,
      unit: material.unit,
      quantity: totalQty,
      mrDetails: mrDetails,
      issuedQuantities: issuedQuantities,
      prMapping: prMapping, // Add PR mapping to issue item
    );
  }

  void _updateMaterialMRItems(List<MaterialRequest> materialRequests) {
    // Clear existing items
    materialMRItems.clear();

    // Get all existing material issues to check issued quantities
    final existingIssues = ref.read(materialIssueListProvider);

    // Helper function to get total issued quantity for an MR item
    double getIssuedQuantityForMRItem(String mrNo, String materialCode) {
      double totalIssued = 0.0;
      for (var issue in existingIssues) {
        for (var item in issue.items) {
          if (item.materialCode == materialCode &&
              item.mrDetails.containsKey(mrNo)) {
            totalIssued += item.mrDetails[mrNo]!.quantity;
          }
        }
      }
      return totalIssued;
    }

    // Closed jobs (final DC done) can't be issued to.
    final closed = closedJobNumbers(ref.read(saleOrderProvider));

    // Filter MRs and their items based on actual issued quantities
    final filteredMRs = materialRequests.where((mr) {
      if (closed.contains(mr.jobNo?.trim())) return false;
      // Filter by selected jobs
      if (!selectedJobs.contains('All') && !selectedJobs.contains(mr.jobNo)) {
        return false;
      }

      // Check if any items in this MR still have pending quantities
      return mr.items.any((mrItem) {
        final issuedQty =
            getIssuedQuantityForMRItem(mr.issueNo, mrItem.materialCode);
        final requestedQty = double.tryParse(mrItem.quantity.toString()) ?? 0.0;
        return issuedQty < requestedQty; // Has pending quantity
      });
    }).toList();

    // Get all materials from filtered MRs
    for (var mr in filteredMRs) {
      for (var mrItem in mr.items) {
        // Check if this specific item has pending quantity
        final issuedQty =
            getIssuedQuantityForMRItem(mr.issueNo, mrItem.materialCode);
        final requestedQty = double.tryParse(mrItem.quantity.toString()) ?? 0.0;
        if (issuedQty >= requestedQty) continue; // Skip if fully issued

        // Get the material
        final material = ref.read(materialListProvider).firstWhere(
              (m) => m.partNo == mrItem.materialCode,
              orElse: () => MaterialItem(
                slNo: mrItem.materialCode,
                description: mrItem.materialDescription,
                partNo: mrItem.materialCode,
                unit: mrItem.unit,
                category: 'General',
                subCategory: '',
              ),
            );

        // Add to materialMRItems
        materialMRItems.add((material, mrItem, mr));

        // Initialize controllers if not exists
        final key = '${material.partNo}_${mr.issueNo}';
        if (!qtyControllers.containsKey(key)) {
          qtyControllers[key] = TextEditingController();
        }
      }
    }

    // Sort materialMRItems by material code and MR number
    materialMRItems.sort((a, b) {
      int codeCompare = a.$1.partNo.compareTo(b.$1.partNo);
      if (codeCompare != 0) return codeCompare;
      return a.$3.issueNo.compareTo(b.$3.issueNo);
    });

    // Notify UI to rebuild
    setState(() {});
  }

  void _updateJobFilter() {
    final materialRequests = ref
        .read(materialRequestListProvider)
        .where((mr) => mr.status != 'Completed' && mr.status != 'Issued')
        .toList();
    _updateMaterialMRItems(materialRequests);
  }

  void _updateVendorFilter() {
    final materialRequests = ref
        .read(materialRequestListProvider)
        .where((mr) => mr.status != 'Completed' && mr.status != 'Issued')
        .toList();
    _updateMaterialMRItems(materialRequests);
  }

  Future<void> _saveMaterialIssue() async {
    if (!_formKey.currentState!.validate()) return;

    final issueDate = DateFormat('dd-MM-yyyy').format(DateTime.now());
    final issueNo = widget.existingIssue?.issueNo ??
        ref.read(materialIssueProvider.notifier).generateIssueNo();

    // Check if any items are selected and have valid quantities
    bool hasSelectedItems = false;
    for (var item in materialMRItems) {
      final material = item.$1;
      final mrItem = item.$2;
      final mr = item.$3;
      final key = '${material.partNo}_${mr.issueNo}';

      if (selectedMRs[key] == true) {
        final qty = double.tryParse(qtyControllers[key]?.text ?? '') ?? 0;
        if (qty > 0) {
          hasSelectedItems = true;
          break;
        }
      }
    }

    if (!hasSelectedItems && directLines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Please select at least one item and enter a valid quantity')),
      );
      return;
    }

    for (final line in directLines) {
      final error = _directLineError(line);
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Direct item: $error')),
        );
        return;
      }
    }

    // Group items by material code
    final materialGroups =
        <String, List<(MaterialRequestItem, MaterialRequest)>>{};
    for (var item in materialMRItems) {
      final material = item.$1;
      final mrItem = item.$2;
      final mr = item.$3;
      final key = '${material.partNo}_${mr.issueNo}';

      if (selectedMRs[key] == true) {
        final qty = double.tryParse(qtyControllers[key]?.text ?? '') ?? 0;
        if (qty > 0) {
          materialGroups
              .putIfAbsent(material.partNo, () => [])
              .add((mrItem, mr));
        }
      }
    }

    // Create issue items
    final items = <MaterialIssueItem>[];
    for (var entry in materialGroups.entries) {
      final material =
          materialMRItems.firstWhere((item) => item.$1.partNo == entry.key).$1;
      final issueItem = _createIssueItem(material, entry.value);
      if (issueItem.mrDetails.isNotEmpty) {
        items.add(issueItem);
      }
    }

    final materialIssue = MaterialIssue(
      issueNo: issueNo,
      issueDate: issueDate,
      issuedTo: 'Store',
      items: items,
    );

    try {
      if (widget.existingIssue != null) {
        await ref
            .read(materialIssueProvider.notifier)
            .updateMaterialIssue(materialIssue);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Material Issue updated successfully')),
          );
        }
      } else {
        final directMrNos = await _addDirectItems(issueNo, materialIssue.items);
        await ref.read(materialIssueProvider.notifier).createMaterialIssue(
            materialIssue,
            skipStockMrNos: widget.customerScope ? directMrNos : const {});
        if (widget.customerScope) {
          final saleOrders = ref.read(saleOrderProvider);
          for (final line in directLines) {
            await ref
                .read(customerScopeStockMaintenanceProvider.notifier)
                .consumeForJob(
                  materialCode: line.materialCode!,
                  customerName: customerForBoard(saleOrders, line.jobNo!),
                  jobNo: line.jobNo!,
                  issueNo: issueNo,
                  quantity: double.parse(line.qty.text.trim()),
                );
          }
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Material Issue created successfully')),
          );
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingIssue == null
            ? 'Create Material Issue'
            : 'Edit Material Issue'),
        actions: [
          TextButton(
            onPressed: _saveMaterialIssue,
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Job Filter Button
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      icon: const Icon(Icons.filter_list),
                      label: Text(
                        selectedJobs.contains('All')
                            ? 'All Jobs'
                            : '${selectedJobs.length} Jobs Selected',
                      ),
                      onPressed: () async {
                        final result = await showDialog<List<String>>(
                          context: context,
                          builder: (context) => SelectJobsDialog(
                            selectedJobs: selectedJobs,
                            availableJobs: _getUniqueJobNumbers().toList(),
                          ),
                        );

                        if (result != null) {
                          setState(() {
                            selectedJobs = result;
                            // If no jobs selected, default to 'All'
                            if (selectedJobs.isEmpty) {
                              selectedJobs = ['All'];
                            }
                            // If 'All' is selected, clear other selections
                            if (selectedJobs.contains('All')) {
                              selectedJobs = ['All'];
                            }
                            _updateJobFilter();
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Vendor Filter
                  Expanded(
                    child: DropdownButtonFormField2<String>(
                      value: selectedVendor ?? 'All',
                      decoration: const InputDecoration(
                        labelText: 'Vendor',
                        border: OutlineInputBorder(),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      dropdownSearchData: DropdownSearchData(
                        searchController: _vendorSearchController,
                        searchInnerWidgetHeight: 56,
                        searchInnerWidget: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: TextFormField(
                            controller: _vendorSearchController,
                            decoration: const InputDecoration(
                              hintText: 'Search Vendor... ',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                        searchMatchFn: (item, searchValue) {
                          final val = (item.value ?? '').toString();
                          return val
                              .toLowerCase()
                              .contains(searchValue.toLowerCase());
                        },
                      ),
                      onMenuStateChange: (isOpen) {
                        if (!isOpen) {
                          _vendorSearchController.clear();
                        }
                      },
                      items: _getUniqueVendors()
                          .map((vendor) => DropdownMenuItem(
                                value: vendor,
                                child: Text(vendor),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedVendor = value == 'All' ? null : value;
                          _updateVendorFilter();
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (widget.existingIssue == null) ...[
                _buildDirectSection(),
                const SizedBox(height: 16),
              ],
              // Select All Row
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest
                      .withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: materialMRItems.isNotEmpty &&
                              materialMRItems.every((item) {
                                final key =
                                    '${item.$1.partNo}_${item.$3.issueNo}';
                                return selectedMRs[key] == true;
                              }),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              for (var item in materialMRItems) {
                                final material = item.$1;
                                final mrItem = item.$2;
                                final mr = item.$3;
                                final key = '${material.partNo}_${mr.issueNo}';
                                selectedMRs[key] = value;
                                if (value) {
                                  final issuedQty = mrItem
                                      .issuedQuantities.values
                                      .fold(0.0, (sum, qty) => sum + qty);
                                  final remainingQty =
                                      double.parse(mrItem.quantity) - issuedQty;
                                  qtyControllers[key]?.text =
                                      remainingQty.toString();
                                } else {
                                  qtyControllers[key]?.text = '0';
                                }
                              }
                            });
                          },
                        ),
                        const Text('Select All',
                            style: TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                    Text('Total Items: ${materialMRItems.length}',
                        style: const TextStyle(fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              for (var item in materialMRItems) ...[
                Builder(
                  builder: (context) {
                    final material = item.$1;
                    final mrItem = item.$2;
                    final mr = item.$3;

                    // Filter by vendor if selected
                    if (selectedVendor != null && selectedVendor != 'All') {
                      final vendorName = material.getPreferredVendorName();
                      if (vendorName != selectedVendor) {
                        return const SizedBox.shrink();
                      }
                    }

                    return _buildCompactItemRow(material, mrItem, mr);
                  },
                ),
                const SizedBox(height: 8), // Add spacing between items
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactItemRow(
      MaterialItem material, MaterialRequestItem mrItem, MaterialRequest mr) {
    final materialCode = material.partNo;
    final key = '${materialCode}_${mr.issueNo}';

    // Get stock for this job
    final stockItem = ref
        .read(stockMaintenanceProvider)
        .firstWhere((s) => s.materialCode == materialCode,
            orElse: () => StockMaintenance(
                  materialCode: material.partNo,
                  materialDescription: material.description,
                  unit: material.unit,
                  storageLocation: material.storageLocation ?? '',
                  rackNumber: material.rackNumber ?? '',
                ));

    // Get job-specific stock if available
    final jobNo = mr.jobNo ?? 'General';

    // Get all available PRs for this job
    final availablePRs = stockItem.prDetails.entries
        .where((entry) =>
            entry.value.jobNo == jobNo &&
            entry.value.receivedQuantity > entry.value.issuedQuantity)
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: selectedMRs[key] ?? false,
                  onChanged: (value) {
                    setState(() {
                      selectedMRs[key] = value ?? false;
                      if (!value!) {
                        qtyControllers[key]?.text = '0';
                      }
                    });
                  },
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${material.partNo} - ${material.description}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('MR: ${mr.issueNo} | Job: ${mr.jobNo ?? "General"}'),
                      Text(
                          'Pending Qty: ${mrItem.pendingQuantity} ${material.unit}'),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                if (selectedMRs[key] == true) ...[
                  // Show PR selection dropdown
                  DropdownButton<String>(
                    hint: const Text('Select PR'),
                    value: selectedPRs[key],
                    items: [
                      for (var pr in availablePRs)
                        DropdownMenuItem(
                          value: pr.key,
                          child: Text(
                              '${pr.key} (${pr.value.receivedQuantity - pr.value.issuedQuantity} ${material.unit})'),
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        selectedPRs[key] = value;
                        // Update available quantity based on selected PR
                        final prDetails = stockItem.prDetails[value]!;
                        final availableQty = prDetails.receivedQuantity -
                            prDetails.issuedQuantity;
                        qtyControllers[key]?.text = math
                            .min(availableQty, mrItem.pendingQuantity)
                            .toString();
                      });
                    },
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 120,
                    child: TextFormField(
                      controller: qtyControllers[key],
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Issue Qty',
                        suffixText: material.unit,
                        border: const OutlineInputBorder(),
                      ),
                      enabled: selectedPRs[key] != null,
                      validator: (value) {
                        if (selectedMRs[key] == true) {
                          if (selectedPRs[key] == null) {
                            return 'Select PR';
                          }
                          final qty = double.tryParse(value ?? '') ?? 0;
                          if (qty <= 0) {
                            return 'Required';
                          }
                          final prDetails =
                              stockItem.prDetails[selectedPRs[key]]!;
                          final availableQty = prDetails.receivedQuantity -
                              prDetails.issuedQuantity;
                          if (qty > availableQty) {
                            return 'Exceeds PR';
                          }
                          if (qty > mrItem.pendingQuantity) {
                            return 'Exceeds MR';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Add this field to track selected PRs
  final Map<String, String> selectedPRs = {};

  // Lines issued directly against a job, without an existing MR.
  final List<_DirectLine> directLines = [];

  /// Stock the job can still give for [code]: its job bucket (purchased) or
  /// its customer's customer scope stock, less MR lines already ticked here
  /// for the same job and material.
  double _directAvailable(String jobNo, String code) {
    if (widget.customerScope) {
      final customer = customerForBoard(ref.read(saleOrderProvider), jobNo);
      return ref
              .read(customerScopeStockMaintenanceProvider.notifier)
              .stockForBoard(code, customer)
              ?.currentStock ??
          0.0;
    }
    var available = ref
        .read(stockMaintenanceProvider.notifier)
        .availableStockForJob(code, jobNo);
    for (final (material, _, mr) in materialMRItems) {
      final key = '${material.partNo}_${mr.issueNo}';
      if (material.partNo == code &&
          (mr.jobNo ?? 'General') == jobNo &&
          selectedMRs[key] == true) {
        available -= double.tryParse(qtyControllers[key]?.text ?? '') ?? 0;
      }
    }
    return available;
  }

  String? _directLineError(_DirectLine line) {
    final jobNo = line.jobNo;
    final code = line.materialCode;
    if (jobNo == null || code == null) return 'Select a job and a material';
    final qty = double.tryParse(line.qty.text.trim()) ?? 0;
    if (qty <= 0) return 'Enter a quantity above 0 for $code';
    if (directLines
            .where((l) => l.jobNo == jobNo && l.materialCode == code)
            .length >
        1) {
      return '$code is added twice for job $jobNo';
    }
    final available = _directAvailable(jobNo, code);
    if (qty > available + 0.0001) {
      return 'Only ${available.toStringAsFixed(2)} of $code available on job $jobNo';
    }
    return null;
  }

  /// Creates one MR per job for the direct lines, already marked 'Issued',
  /// and adds the lines to [items] against those MRs. Returns the MR numbers.
  Future<Set<String>> _addDirectItems(
      String issueNo, List<MaterialIssueItem> items) async {
    final mrNotifier = ref.read(materialRequestProvider.notifier);
    final materials = ref.read(materialListProvider);
    final byJob = <String, List<_DirectLine>>{};
    for (final line in directLines) {
      byJob.putIfAbsent(line.jobNo!, () => []).add(line);
    }
    final mrNos = <String>{};
    for (final entry in byJob.entries) {
      final mrNo = mrNotifier.generateRequestNumber();
      final lines = [
        for (final line in entry.value)
          (
            materials.firstWhere((m) => m.partNo == line.materialCode),
            double.parse(line.qty.text.trim())
          )
      ];
      await mrNotifier.addMaterialRequest(MaterialRequest(
        issueNo: mrNo,
        date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
        jobNo: entry.key,
        issuedBy: 'Direct Issue $issueNo',
        status: 'Issued',
        items: [
          for (final (material, qty) in lines)
            MaterialRequestItem(
              materialCode: material.partNo,
              materialDescription: material.description,
              unit: material.unit,
              quantity: qty.toString(),
              issueNo: mrNo,
              issuedQuantities: {issueNo: qty},
            ),
        ],
      ));
      mrNos.add(mrNo);

      for (final (material, qty) in lines) {
        var item =
            items.where((i) => i.materialCode == material.partNo).firstOrNull;
        if (item == null) {
          item = MaterialIssueItem(
            materialCode: material.partNo,
            materialDescription: material.description,
            unit: material.unit,
            quantity: 0,
            mrDetails: {},
            issuedQuantities: {},
            prMapping: {},
          );
          items.add(item);
        }
        item.mrDetails[mrNo] =
            ItemMRDetails(mrNo: mrNo, jobNo: entry.key, quantity: qty);
        item.issuedQuantities[mrNo] = qty;
        item.quantity += qty;
      }
    }
    return mrNos;
  }

  Widget _searchDropdown({
    required String hint,
    required String? value,
    required List<(String, String)> options,
    required TextEditingController search,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField2<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: hint,
        border: const OutlineInputBorder(),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
      dropdownSearchData: DropdownSearchData(
        searchController: search,
        searchInnerWidgetHeight: 56,
        searchInnerWidget: Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextFormField(
            controller: search,
            decoration: InputDecoration(
              hintText: 'Search $hint...',
              border: const OutlineInputBorder(),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
        ),
        searchMatchFn: (item, searchValue) {
          final label = (item.child as Text).data ?? '';
          return label.toLowerCase().contains(searchValue.toLowerCase());
        },
      ),
      onMenuStateChange: (isOpen) {
        if (!isOpen) search.clear();
      },
      items: [
        for (final (v, label) in options)
          DropdownMenuItem(
              value: v, child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
      onChanged: onChanged,
    );
  }

  Widget _buildDirectSection() {
    final jobs = {
      for (final order in ref.watch(saleOrderProvider))
        // Closed jobs (final DC done) can't take new issues.
        if (order.jobNo.trim().isNotEmpty &&
            order.jobStatus != closedJobStatus)
          order.jobNo.trim(),
    }.toList()
      ..sort();
    final materials = ref.watch(materialListProvider);
    // Rebuild when stock changes (e.g. after a stock transfer).
    ref.watch(stockMaintenanceProvider);
    ref.watch(customerScopeStockMaintenanceProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.customerScope
                        ? 'Issue directly (no Material Request) - from the board customer\'s customer scope stock'
                        : 'Issue directly (no Material Request) - from the job\'s stock',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add item directly'),
                  onPressed: () => setState(() => directLines.add(_DirectLine())),
                ),
              ],
            ),
            for (final line in directLines)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _searchDropdown(
                        hint: 'Job No',
                        value: line.jobNo,
                        options: [for (final j in jobs) (j, j)],
                        search: line.jobSearch,
                        onChanged: (v) => setState(() => line.jobNo = v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 4,
                      child: _searchDropdown(
                        hint: 'Material',
                        value: line.materialCode,
                        // Map dedupes repeated part numbers (dropdown asserts on duplicates).
                        options: {
                          for (final m in materials)
                            m.partNo: '${m.partNo} - ${m.description}'
                        }.entries.map((e) => (e.key, e.value)).toList(),
                        search: line.materialSearch,
                        onChanged: (v) => setState(() => line.materialCode = v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 130,
                      child: Text(
                        line.jobNo == null || line.materialCode == null
                            ? 'Available: -'
                            : 'Available: ${_directAvailable(line.jobNo!, line.materialCode!).toStringAsFixed(2)}',
                      ),
                    ),
                    SizedBox(
                      width: 120,
                      child: TextFormField(
                        controller: line.qty,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Issue Qty',
                          border: OutlineInputBorder(),
                        ),
                        // Checked on save (_directLineError) with a snackbar.
                      ),
                    ),
                    if (!widget.customerScope)
                      IconButton(
                        icon: const Icon(Icons.swap_horiz_rounded, size: 20),
                        tooltip: 'Stock Transfer',
                        onPressed: line.materialCode == null
                            ? null
                            : () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => StockTransferPage(
                                        materialCode: line.materialCode!),
                                  ),
                                );
                                if (mounted) setState(() {});
                              },
                      ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      tooltip: 'Remove',
                      onPressed: () => setState(() {
                        directLines.remove(line);
                        line.dispose();
                      }),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DirectLine {
  String? jobNo;
  String? materialCode;
  final qty = TextEditingController();
  final jobSearch = TextEditingController();
  final materialSearch = TextEditingController();

  void dispose() {
    qty.dispose();
    jobSearch.dispose();
    materialSearch.dispose();
  }
}
