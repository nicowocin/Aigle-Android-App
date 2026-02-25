class RecentActivityService {
  static final RecentActivityService _instance = RecentActivityService._internal();
  factory RecentActivityService() => _instance;
  RecentActivityService._internal();

  final List<Map<String, dynamic>> _recentItems = [];

  List<Map<String, dynamic>> get recentItems => List.unmodifiable(_recentItems);

  Future<void> addRecentItem(Map<String, dynamic> item, {String action = 'Modified'}) async {
    final medicineId = item['medicine_id'];
    if (medicineId == null) return;

    final taggedItem = {
      ...item,
      'action': action,
      'timestamp': DateTime.now().toIso8601String(),
    };

    _recentItems.removeWhere((existing) => existing['medicine_id'] == medicineId);
    _recentItems.insert(0, taggedItem);

    if (_recentItems.length > 20) {
      _recentItems.removeRange(20, _recentItems.length);
    }
  }
}
