import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../main.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _alerts = [];
  List<Map<String, dynamic>> _filteredAlerts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchAlerts();
  }

  Future<void> _fetchAlerts() async {
    final allAlerts = await _supabaseService.getAlerts();
    final activeAlerts = allAlerts.where((a) =>
      (a['status'] ?? '').toString().toLowerCase() == 'active'
    ).toList();

    setState(() {
      _alerts = activeAlerts;
      _filteredAlerts = List.from(activeAlerts);
      _loading = false;
    });
  }

  void _onSearch() {
    final term = _searchController.text.trim().toLowerCase();
    setState(() {
      if (term.isEmpty) {
        _filteredAlerts = List.from(_alerts);
      } else {
        _filteredAlerts = _alerts.where((alert) {
          final type = (alert['alert_type'] ?? '').toString().toLowerCase();
          final status = (alert['status'] ?? '').toString().toLowerCase();
          final medicineId = (alert['medicine_id'] ?? '').toString().toLowerCase();
          final medicineName = (alert['medicines']?['name'] ?? '').toString().toLowerCase();
          return type.contains(term) || status.contains(term) || medicineId.contains(term) || medicineName.contains(term);
        }).toList();
      }
    });
  }

  void _onReset() {
    setState(() {
      _searchController.clear();
      _filteredAlerts = List.from(_alerts);
    });
  }

  Future<void> _dismissAlert(int alertId) async {
    await _supabaseService.dismissAlert(alertId);
    _fetchAlerts();

    //refresh for notif
    MainScreen.of(context)?.fetchNotificationCount();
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
            "Notifications",
            style: TextStyle(
              fontFamily: 'monospace',
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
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
                            labelText: 'Search alerts',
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
                        child: const Text("Search", style: TextStyle(color: Color(0xFF648453), fontFamily: 'monospace')),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _onReset,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEFD776),
                        ),
                        child: const Text("Reset", style: TextStyle(color: Color(0xFF648453), fontFamily: 'monospace')),
                      ),
                    ],
                  ),
                ),

                // ─── ALERT LIST ───────────────────────────────────────
                Expanded(
                  child: _filteredAlerts.isEmpty
                      ? const Center(child: Text("No notifications found."))
                      : ListView.builder(
                          itemCount: _filteredAlerts.length,
                          itemBuilder: (context, index) {
                            final alert = _filteredAlerts[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: ListTile(
                                title: Text(
                                  "Alert #${alert['alert_id'] ?? 'N/A'} - ${alert['alert_type'] ?? 'Unknown'}",
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                "Medicine: ${alert['medicines']?['name'] ?? 'Unknown'}\n"
                                "Medicine ID: ${alert['medicine_id'] ?? 'N/A'}\n"
                                "Quantity: ${alert['medicines']?['quantity'] ?? 'N/A'}\n"
                                "Lot No: ${alert['medicines']?['lot_no'] ?? 'N/A'}\n"
                                "Location: ${alert['medicines']?['storage_location'] ?? 'N/A'}\n"
                                "Threshold: ${alert['threshold'] ?? 'N/A'}\n"
                                "Status: ${alert['status'] ?? 'N/A'}\n"
                                "Created At: ${alert['created_at'] ?? 'N/A'}",
                                ),
                                isThreeLine: true,
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  tooltip: "Dismiss",
                                  onPressed: () async {
                                    final confirmed = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text("Dismiss Alert"),
                                        content: const Text("Are you sure you want to dismiss this alert?"),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(context, false),
                                            child: const Text("Cancel"),
                                          ),
                                          TextButton(
                                            onPressed: () => Navigator.pop(context, true),
                                            child: const Text("Dismiss", style: TextStyle(color: Colors.red)),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirmed == true) {
                                      await _dismissAlert(alert['alert_id']);
                                    }
                                  },
                                ),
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
