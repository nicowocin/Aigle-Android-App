import 'package:intl/intl.dart';

String formatLocalTimestamp(String? isoString) {
  if (isoString == null || isoString.isEmpty) return 'N/A';
  final dateTime = DateTime.tryParse(isoString);
  if (dateTime == null) return 'Invalid date';

  final phTime = dateTime.toLocal();
  return DateFormat('MMM d, yyyy • hh:mm a').format(phTime);
}


String formatRelativeTime(String? isoString) {
  if (isoString == null || isoString.isEmpty) return 'N/A';
  final dateTime = DateTime.tryParse(isoString);
  if (dateTime == null) return 'Invalid date';

  final localTime = dateTime.toLocal();
  final difference = DateTime.now().difference(localTime);

  if (difference.inSeconds < 60) {
    return '${difference.inSeconds} seconds ago';
  } else if (difference.inMinutes < 60) {
    return '${difference.inMinutes} minutes ago';
  } else if (difference.inHours < 24) {
    return '${difference.inHours} hours ago';
  } else if (difference.inDays < 7) {
    return '${difference.inDays} days ago';
  } else {
    return DateFormat('MMM d, yyyy').format(localTime);
  }
}

String? nullIfEmpty(String? value) {
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}

String displayOrNA(String? value) {
  return value?.trim().isEmpty ?? true ? 'N/A' : value!;
}