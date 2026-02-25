import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/supabase_service.dart';
import '../services/recent_activity_service.dart'; // for RECENTS
import '../utils.dart';


class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _expiryDateController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _storageLocationController = TextEditingController();
  final TextEditingController _manufacturerIdController = TextEditingController();
  final TextEditingController _supplierIdController = TextEditingController();
  final TextEditingController _lotNoController = TextEditingController();
  final TextEditingController _skuController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();

  @override
  void dispose() {
    _scrollController.dispose();
    _barcodeController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _expiryDateController.dispose();
    _quantityController.dispose();
    _storageLocationController.dispose();
    _manufacturerIdController.dispose();
    _supplierIdController.dispose();
    _lotNoController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      _expiryDateController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  bool validateRequiredField(BuildContext context, String value, String fieldName) {
  if (value.trim().isEmpty) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Missing $fieldName"),
        content: Text("Please enter a $fieldName. $fieldName is required."),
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

  Future<void> _saveItem() async {
  if (_formKey.currentState!.validate()) {
    if (!validateRequiredField(context, _nameController.text, "Name")) return;
    if (!validateRequiredField(context, _expiryDateController.text, "Expiry Date")) return;
    if (!validateRequiredField(context, _quantityController.text, "Quantity")) return;
    if (!validateRequiredField(context, _unitController.text, "Unit")) return;
    if (!validateRequiredField(context, _storageLocationController.text, "Storage Location")) return;
    if (!validateRequiredField(context, _lotNoController.text, "Lot No")) return;


    try {
      final newItem = await SupabaseService().addItem(
        name: _nameController.text.trim(),
        description: nullIfEmpty(_descriptionController.text), // optional
        expiryDate: _expiryDateController.text.trim(),
        quantity: int.tryParse(_quantityController.text.trim()),
        unit: _unitController.text.trim(), // required
        storageLocation: _storageLocationController.text.trim(), // required
        manufacturerId: int.tryParse(_manufacturerIdController.text.trim()), // optional
        supplierId: int.tryParse(_supplierIdController.text.trim()), // optional
        lotNo: _lotNoController.text.trim(), // required
        synced: true,
        sku: nullIfEmpty(_skuController.text), // optional
        barcode: nullIfEmpty(_barcodeController.text), // optional
    );

      final enrichedItem = await SupabaseService().getMedicineById(newItem['medicine_id']);
    if (enrichedItem != null) {
    await RecentActivityService().addRecentItem(enrichedItem);
  }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Medicine added successfully!")),
      );
      Navigator.pop(context, 'goHome');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  backgroundColor: const Color(0xFF648453),
  iconTheme: const IconThemeData(color: Colors.white), // ← This line changes the back button color
  title: const Text("Add Medicine", style: TextStyle(fontFamily: 'monospace', color: Colors.white)),
  centerTitle: true,
),
      body: SafeArea(
        child: Scrollbar(
          controller: _scrollController,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Container(
                    height: 250,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.blueAccent, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: MobileScanner(
                        onDetect: (capture) {
                          for (final barcode in capture.barcodes) {
                            setState(() {
                              _barcodeController.text = barcode.rawValue ?? "";
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _barcodeController,
                    decoration: const InputDecoration(labelText: "Barcode"),
                  ),

                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: "Name"),
                    textInputAction: TextInputAction.next,
                    validator: (value) => value!.isEmpty ? "Enter name" : null,
                  ),

                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: "Description"),
                    textInputAction: TextInputAction.next,
                  ),

                  TextFormField(
                    controller: _expiryDateController,
                    readOnly: true,
                    decoration: const InputDecoration(labelText: "Expiry Date"),
                    onTap: () => _selectDate(context),
                    validator: (value) => value!.isEmpty ? "Select date" : null,
                  ),

                  TextFormField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Quantity"),
                    textInputAction: TextInputAction.next,
                  ),

                  TextFormField(
                  controller: _unitController,
                  decoration: const InputDecoration(labelText: "Unit"),
                  textInputAction: TextInputAction.next,
                ),

                  TextFormField(
                    controller: _storageLocationController,
                    decoration: const InputDecoration(labelText: "Storage Location"),
                    textInputAction: TextInputAction.next,
                  ),

                  TextFormField(
                    controller: _manufacturerIdController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Manufacturer ID"),
                    textInputAction: TextInputAction.next,
                  ),

                  TextFormField(
                    controller: _supplierIdController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Supplier ID"),
                    textInputAction: TextInputAction.next,
                  ),

                  TextFormField(
                    controller: _lotNoController,
                    decoration: const InputDecoration(labelText: "Lot No"),
                    textInputAction: TextInputAction.next,
                  ),

                  TextFormField(
                    controller: _skuController,
                    decoration: const InputDecoration(labelText: "SKU"),
                  ),
                  
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: _saveItem,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF648453),
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 30),
                        ),
                        child: const Text("Save", style: TextStyle(color: Color(0xFFEFD776))),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 30),
                        ),
                        child: const Text("Cancel", style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}