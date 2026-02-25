import 'package:supabase_flutter/supabase_flutter.dart';

class MedicinesService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Fetch all medicines
  Future<List<Map<String, dynamic>>> getMedicines() async {
    final response = await _client
        .from('medicines')
        .select()
        .order('medicine_id', ascending: true);

    return List<Map<String, dynamic>>.from(response);
  }

  /// Add a new medicine
  Future<void> addMedicine({
    required String name,
    String? description,
    required String expiryDate,
    required int quantity,
    required String unit, // ← FIXED: was int, now matches schema
    String? storageLocation,
    int? manufacturerId,
    int? supplierId,
    String? lotNo, // ← NEW
    String? sku,   // ← NEW
  }) async {
    await _client.from('medicines').insert({
      'name': name,
      'description': description,
      'expiry_date': expiryDate,
      'quantity': quantity,
      'unit': unit,
      'storage_location': storageLocation,
      'manufacturer_id': manufacturerId,
      'supplier_id': supplierId,
      'lot_no': lotNo, // ← NEW
      'sku': sku,      // ← NEW
    });
  }

  /// Delete a medicine
  Future<void> deleteMedicine(int medicineId) async {
    await _client.from('medicines').delete().eq('medicine_id', medicineId);
  }

  /// Update a medicine
  Future<void> updateMedicine(
    int medicineId, {
    String? name,
    String? description,
    String? expiryDate,
    int? quantity,
    String? unit, // ← FIXED: was int, now matches schema
    String? storageLocation,
    int? manufacturerId,
    int? supplierId,
    String? lotNo,
    String? sku, // ← NEW
    bool? synced,
  }) async {
    final Map<String, dynamic> updates = {};

    if (name != null) updates['name'] = name;
    if (description != null) updates['description'] = description;
    if (expiryDate != null) updates['expiry_date'] = expiryDate;
    if (quantity != null) updates['quantity'] = quantity;
    if (unit != null) updates['unit'] = unit;
    if (storageLocation != null) updates['storage_location'] = storageLocation;
    if (manufacturerId != null) updates['manufacturer_id'] = manufacturerId;
    if (supplierId != null) updates['supplier_id'] = supplierId;
    if (lotNo != null) updates['lot_no'] = lotNo; // ← FIXED: was supplierId
    if (sku != null) updates['sku'] = sku;        // ← NEW
    if (synced != null) updates['synced'] = synced;

    await _client
        .from('medicines')
        .update(updates)
        .eq('medicine_id', medicineId);
  }
}
