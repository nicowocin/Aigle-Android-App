import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../services/recent_activity_service.dart';
import '../utils.dart';
import 'package:intl/intl.dart';


class Inventory extends StatefulWidget {
  const Inventory({super.key});

  @override
  State<Inventory> createState() => _InventoryState();
}

class _InventoryState extends State<Inventory> {
  final SupabaseService _supabaseService = SupabaseService();
  final RecentActivityService _recentService = RecentActivityService();

  List<Map<String, dynamic>> _medicines = [];
  List<Map<String, dynamic>> _filteredMedicines = [];
  bool _loading = true;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchMedicines();
  }

  Future<void> _fetchMedicines() async {
    final medicines = await _supabaseService.getMedicines();
    setState(() {
      _medicines = medicines;
      _filteredMedicines = List.from(medicines);
      _loading = false;
    });
  }

  void _onSearch() {
    final term = _searchController.text.trim().toLowerCase();
    setState(() {
      if (term.isEmpty) {
        _filteredMedicines = List.from(_medicines);
      } else {
        _filteredMedicines = _medicines
            .where((m) => (m['name'] as String).toLowerCase().contains(term))
            .toList();
      }
    });
  }

  void _onReset() {
    setState(() {
      _searchController.clear();
      _filteredMedicines = List.from(_medicines);
    });
  }

  Future<void> _deleteMedicine(Map<String, dynamic> medicine) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Confirm Delete"),
      content: const Text("Are you sure you want to delete this item?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text("Delete", style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    _recentService.addRecentItem({
      'medicine_id': medicine['medicine_id'],
      'name': medicine['name'],
      'quantity': medicine['quantity'],
      'unit': medicine['unit'],
      'expiry_date': medicine['expiry_date'],
      'lot_no': medicine['lot_no'],
      'storage_location': medicine['storage_location'],
      'sku': medicine['sku'],
      'barcode': medicine['barcode'],
      'created_at': medicine['created_at'],
      'updated_at': medicine['updated_at'],
    }, action: 'Deleted');

    await _supabaseService.archiveMedicineAndDismissAlerts(medicine['medicine_id']);
    _fetchMedicines();
  }
}

bool validateRequiredField(BuildContext context, String value, String fieldName) {
  if (value.trim().isEmpty) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Missing $fieldName"),
        content: Text("Please enter a $fieldName. This field cannot be left blank."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
    return false;
  }
  return true;
}

Future<void> _updateMedicine(int id, Map<String, dynamic> medicine) async {
  await showDialog(
    context: context,
    builder: (context) {
      final nameController = TextEditingController(text: medicine['name']);
      final descriptionController = TextEditingController(text: medicine['description'] ?? '');
      final quantityController = TextEditingController(text: (medicine['quantity'] ?? '').toString());
      final locationController = TextEditingController(text: medicine['storage_location'] ?? '');
      final skuController = TextEditingController(text: medicine['sku'] ?? '');
      final barcodeController = TextEditingController(text: medicine['barcode'] ?? '');
      final unitController = TextEditingController(text: medicine['unit'] ?? '');
      final lotNoController = TextEditingController(text: medicine['lot_no'] ?? '');
      final manufacturerIdController = TextEditingController(text: medicine['manufacturer_id']?.toString() ?? '');
      final supplierIdController = TextEditingController(text: medicine['supplier_id']?.toString() ?? '');

      DateTime selectedExpiry = medicine['expiry_date'] != null
          ? DateTime.tryParse(medicine['expiry_date']) ?? DateTime.now()
          : DateTime.now();

      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Update Medicine"),
              content: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
            TextField(controller: descriptionController, decoration: const InputDecoration(labelText: "Description")),
            TextField(controller: quantityController, decoration: const InputDecoration(labelText: "Quantity"), keyboardType: TextInputType.number),
            TextField(controller: locationController, decoration: const InputDecoration(labelText: "Storage Location")),
            TextField(controller: skuController, decoration: const InputDecoration(labelText: "SKU")),
            TextField(controller: barcodeController, decoration: const InputDecoration(labelText: "Barcode")),
            TextField(controller: unitController, decoration: const InputDecoration(labelText: "Unit")),
            TextField(controller: manufacturerIdController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Manufacturer ID")),
            TextField(controller: supplierIdController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Supplier ID")),
            TextField(controller: lotNoController, decoration: const InputDecoration(labelText: "Lot No")),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text("Expiry: ${DateFormat('yyyy-MM-dd').format(selectedExpiry)}"),
                ),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedExpiry,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() => selectedExpiry = picked);
                    }
                  },
                  child: const Text("Pick Date"),
                ),
              ],
            ),
          ],
        ),
      ),

            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () async {
                  if (!validateRequiredField(context, unitController.text, "Unit")) return;
                  if (!validateRequiredField(context, locationController.text, "Storage Location")) return;
                  if (!validateRequiredField(context, lotNoController.text, "Lot No")) return;

                  final updatedItem = {
                    'medicine_id': id,
                    'name': nameController.text.trim(),
                    'description': nullIfEmpty(descriptionController.text),
                    'quantity': int.tryParse(quantityController.text.trim()) ?? 0,
                    'storage_location': locationController.text.trim(),
                    'sku': nullIfEmpty(skuController.text),
                    'barcode': nullIfEmpty(barcodeController.text),
                    'unit': nullIfEmpty(unitController.text),
                    'lot_no': nullIfEmpty(lotNoController.text),
                    'expiry_date': selectedExpiry.toIso8601String(),
                    'manufacturer_id': int.tryParse(manufacturerIdController.text.trim()),
                    'supplier_id': int.tryParse(supplierIdController.text.trim()),
                    'updated_at': DateTime.now().toUtc().toIso8601String(),
                    'created_at': medicine['created_at'],
                  };

                  await _supabaseService.updateMedicine(id, updatedItem);
                  _recentService.addRecentItem(updatedItem, action: 'Modified');
                  Navigator.pop(context);
                  _fetchMedicines();
                },
                child: const Text("Save"),
              ),
            ],
          );
        },
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF648453),
        elevation: 0,
        title: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  "Inventory",
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Image.asset(
                    'assets/logo.png',
                    height: 40,
                    width: 40,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    "Aigle",
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ─── SEARCH & RESET ──────────────────────────────────
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            labelText: 'Search by Item',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _onSearch,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEFD776),
                        ),
                        child: const Text("Search",
                            style: TextStyle(color: Color(0xFF648453), fontFamily: 'monospace')),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _onReset,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEFD776),
                        ),
                        child: const Text("Reset",
                            style: TextStyle(color: Color(0xFF648453), fontFamily: 'monospace')),
                      ),
                    ],
                  ),
                ),

                // ─── FILTERED LIST ────────────────────────────────────
                Expanded(
                  child: _filteredMedicines.isEmpty
                      ? const Center(child: Text("No items found."))
                      : ListView.builder(
                          itemCount: _filteredMedicines.length,
                          itemBuilder: (context, index) {
                            final medicine = _filteredMedicines[index];
                            return Card(
                              child: ListTile(
                                title: Text(medicine['name'] ?? ''),
                                subtitle: Text(
                                  "ID: ${medicine['medicine_id'] ?? 'N/A'}\n"
                                  "Barcode: ${medicine['barcode'] ?? 'N/A'}\n"
                                  "Description: ${displayOrNA(medicine['description'])}\n"
                                  "Expiry: ${medicine['expiry_date'] ?? 'N/A'}\n"
                                  "Quantity: ${medicine['quantity'] ?? 'N/A'}\n"
                                  "Unit: ${medicine['unit'] ?? 'N/A'}\n"
                                  "Location: ${medicine['storage_location'] ?? 'N/A'}\n"
                                  "Manufacturer ID: ${medicine['manufacturer_id'] ?? 'N/A'}\n"
                                  "Supplier ID: ${medicine['supplier_id'] ?? 'N/A'}\n"
                                  "Lot No: ${medicine['lot_no'] ?? 'N/A'}\n"
                                  "SKU: ${medicine['sku'] ?? 'N/A'}\n"
                                  "Created At: ${formatLocalTimestamp(medicine['created_at'])}\n"
                                  "Last Updated: ${formatRelativeTime(medicine['updated_at'])}",
                                ),
                                 
                                onTap: () async {
                                  await _recentService.addRecentItem(medicine);
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text(medicine['name'] ?? ''),
                                      content: Text(
                                        'ID: ${medicine['medicine_id'] ?? 'N/A'}\n'
                                        'Description: ${displayOrNA(medicine['description'])}\n'
                                        'Quantity: ${medicine['quantity'] ?? 0}\n'
                                        'Unit: ${medicine['unit'] ?? ''}\n'
                                        'Expiry Date: ${medicine['expiry_date'] ?? 'N/A'}\n'
                                        'Lot No: ${medicine['lot_no'] ?? 'N/A'}\n'
                                        'Storage Location: ${medicine['storage_location'] ?? 'N/A'}\n'
                                        'Manufacturer ID: ${medicine['manufacturer_id'] ?? 'N/A'}\n'
                                        'Supplier ID: ${medicine['supplier_id'] ?? 'N/A'}\n'
                                        'SKU: ${medicine['sku'] ?? 'N/A'}\n'
                                        "Barcode: ${medicine['barcode'] ?? 'N/A'}\n"
                                        'Created At: ${formatLocalTimestamp(medicine['created_at'])}\n'
                                        'Updated At: ${formatLocalTimestamp(medicine['updated_at'])}',
                                        ),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                            _updateMedicine(
                                                medicine['medicine_id'],
                                                medicine);
                                          },
                                          child: const Text('Edit'),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                            _deleteMedicine(medicine);
                                          },
                                          child: const Text('Delete',
                                              style: TextStyle(
                                                  color: Colors.red)),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text('Close'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
