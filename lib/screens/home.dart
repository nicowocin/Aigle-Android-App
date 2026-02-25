import 'package:flutter/material.dart';
import '../services/recent_activity_service.dart';
import '../services/supabase_service.dart'; // for inventory
import '../utils.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int totalInventory = 0;
  int alertCount = 0;
  int expiringSoonCount = 0;
  int lowStockCount = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final total = await SupabaseService().getTotalInventoryCount();
    final alerts = await SupabaseService().getAlertCount();
    final expiringSoon = await SupabaseService().getExpiringSoonCount();
    final lowStock = await SupabaseService().getLowStockCount();


    setState(() {
      totalInventory = total;
      alertCount = alerts;
      expiringSoonCount = expiringSoon;
      lowStockCount = lowStock;
    });
  }

  List<Map<String, dynamic>> get dashboardItems => [
    {"label": "Total Inventory", "count": totalInventory},
    {"label": "Expiring Soon", "count": expiringSoonCount},
    {"label": "Low Stock", "count": lowStockCount},
    {"label": "Notifications", "count": alertCount},
  ];

  @override
  Widget build(BuildContext context) {
    final recentItems = RecentActivityService().recentItems;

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
            "Home",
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



      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── DASHBOARD ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green, width: 2),
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[200],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "DASHBOARD",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 2,
                        ),
                    itemCount: dashboardItems.length,
                    itemBuilder: (context, index) {
                      final item = dashboardItems[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.black26),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                item["label"],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item["count"].toString(),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // RECENTS 
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              "RECENTS",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: recentItems.isEmpty
                ? const Center(child: Text("No recent activity yet."))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: recentItems.length,
                    itemBuilder: (context, index) {
                      final item = recentItems[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                        title: Text(item['name'] ?? 'Unnamed item'),
                        subtitle: Text(
                          "Action: ${item['action'] ?? 'Modified'}\n"
                          "Barcode: ${displayOrNA(item['barcode'])}\n"
                          "Description: ${displayOrNA(item['description'])}\n"
                          "Expiry: ${item['expiry_date'] ?? '—'}\n"
                          "Quantity: ${item['quantity']?.toString() ?? '—'}\n"
                          "Unit: ${item['unit'] ?? '—'}\n"
                          "Location: ${item['storage_location'] ?? '—'}\n"
                          "Manufacturer ID: ${item['manufacturer_id'] ?? 'N/A'}\n"
                          "Supplier ID: ${item['supplier_id'] ?? 'N/A'}\n"
                          "Lot No: ${item['lot_no'] ?? '—'}\n"
                          "SKU: ${displayOrNA(item['sku'])}\n"
                          "Created At: ${formatLocalTimestamp(item['created_at'])}\n"
                          "Last Updated: ${formatRelativeTime(item['updated_at'])}"
                        ),
                        leading: Icon(
                          item['action'] == 'Deleted' ? Icons.delete : Icons.history,
                          color: item['action'] == 'Deleted' ? Colors.red : Colors.green,
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {}, // view lang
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
