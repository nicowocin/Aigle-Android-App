import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  // Singleton pattern
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  // Access the Supabase client
  final SupabaseClient client = Supabase.instance.client;

  /// ---------------------------
  /// CREATE: Add a new medicine
  /// ---------------------------
  Future<Map<String, dynamic>> addItem({
    required String name,
    String? description,
    String? expiryDate,
    int? quantity,
    String? unit,
    String? storageLocation,
    int? manufacturerId,
    int? supplierId,
    String? lotNo,
    String? sku, 
    String? barcode,
    bool? synced,
  }) async {
    final response = await client
        .from('medicines')
        .insert({
          'name': name,
          'description': description,
          'expiry_date': expiryDate,
          'quantity': quantity,
          'unit': unit,
          'storage_location': storageLocation,
          'manufacturer_id': manufacturerId,
          'supplier_id': supplierId,
          'lot_no': lotNo,
          'sku': sku,
          'barcode': barcode,
          'synced': synced,
        })
        .select()
        .single();

    return Map<String, dynamic>.from(response);
  }

  /// ---------------------------
/// READ: Get all medicines with manufacturer and supplier names
/// ---------------------------
Future<List<Map<String, dynamic>>> getMedicines() async {
  final response = await client
      .from('medicines')
      .select('*').eq('archived', false)
      .order('created_at', ascending: false);
  return List<Map<String, dynamic>>.from(response);
}


  /// ---------------------------
  /// READ: Get a single medicine by ID
  /// ---------------------------
  Future<Map<String, dynamic>?> getMedicineById(int id) async {
  final response = await client
      .from('medicines')
      .select('*')
      .eq('medicine_id', id)
      .single();
  return Map<String, dynamic>.from(response);
}

  /// ---------------------------
  /// UPDATE: Update a medicine by ID
  /// ---------------------------
Future<void> updateMedicine(int id, Map<String, dynamic> data) async {
  await client.from('medicines').update(data).eq('medicine_id', id);

  // Auto-dismiss low stock alerts if quantity is now sufficient
  if (data.containsKey('quantity')) {
    final int newQty = data['quantity'] ?? 0;
    if (newQty > 15) {
      await client
          .from('alerts')
          .update({'status': 'dismissed'})
          .eq('medicine_id', id)
          .eq('alert_type', 'low_stock')
          .eq('status', 'active');
    }
  }
}

  /// ---------------------------
  /// DELETE: Remove a medicine by ID
  /// ---------------------------
  Future<void> deleteMedicine(int id) async {
    await client.from('medicines').delete().eq('medicine_id', id);
  }

  /// ---------------------------
  /// Optional: Check connection
  /// ---------------------------
  Future<bool> checkConnection() async {
    try {
      final result = await client.from('medicines').select().limit(1);
      return result.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// ---------------------------
  /// DASHBOARD: Total Inventory
  /// ---------------------------
  Future<int> getTotalInventoryCount() async {
    final response = await client.from('medicines').select('quantity');
    final List<dynamic> items = response;
    return items.fold<int>(0, (sum, item) => sum + (item['quantity'] as int? ?? 0)); // ← FIXED
  }

  /// ---------------------------
  /// DASHBOARD: Active Alerts
  /// ---------------------------
  Future<int> getAlertCount() async {
    final response = await Supabase.instance.client
        .from('alerts')
        .select('alert_id')
        .eq('status', 'active');

    final List<dynamic> data = response;
    return data.length;
  }

  /// ---------------------------
  /// DASHBOARD: Expiring Soon
  /// ---------------------------
  Future<int> getExpiringSoonCount() async {
  final today = DateTime.now();
  final cutoff = today.add(const Duration(days: 30));

  final response = await Supabase.instance.client
      .from('medicines')
      .select('expiry_date')
      .eq('archived', false);

  final List<dynamic> items = response as List<dynamic>;
  int count = 0;

  for (final item in items) {
    final dateStr = item['expiry_date'];
    if (dateStr is String) {
      final expiryDate = DateTime.tryParse(dateStr);
      if (expiryDate != null &&
          expiryDate.isAfter(today.subtract(const Duration(days: 1))) &&
          expiryDate.isBefore(cutoff.add(const Duration(days: 1)))) {
        count++;
      }
    }
  }

  return count;
}


  /// ---------------------------
  /// DASHBOARD: Low Stock
  /// ---------------------------
  Future<int> getLowStockCount() async {
    final response = await Supabase.instance.client
        .from('medicines')
        .select('medicine_id, quantity');

    final List<dynamic> items = response;
    int count = 0;

    for (final item in items) {
      final qty = item['quantity'];
      if (qty is int && qty <= 15) {
        count++;
      }
    }

    return count;
  }

  /// ---------------------------
  /// ALERTS: Get All
  /// ---------------------------
  Future<List<Map<String, dynamic>>> getAlerts() async {
    final response = await Supabase.instance.client
        .from('alerts')
        .select('alert_id, alert_type, status, threshold, created_at, medicine_id, medicines(name, quantity, lot_no, storage_location)')
        .eq('status', 'active')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  /// ---------------------------
  /// ALERTS: Dismiss
  /// ---------------------------
  Future<void> dismissAlert(int alertId) async {
    await Supabase.instance.client
        .from('alerts')
        .update({'status': 'dismissed'})
        .eq('alert_id', alertId);
  }

  /// ---------------------------
  /// ARCHIVE ITEM AND ALERT
  /// ---------------------------
Future<void> archiveMedicineAndDismissAlerts(int medicineId) async {
  final now = DateTime.now().toUtc().toIso8601String();

  await client
      .from('medicines')
      .update({'archived': true, 'updated_at': now})
      .eq('medicine_id', medicineId);

  await client
      .from('alerts')
      .update({'status': 'dismissed'})
      .eq('medicine_id', medicineId);
}

}