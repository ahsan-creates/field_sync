import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class AppUtils {
  AppUtils._();

  static const _uuid = Uuid();

  static String generateId() => _uuid.v4();

  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('MMM dd, hh:mm a').format(date);
  }

  static String formatLocation(double lat, double lng) {
    return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
  }

  static double mockCoordinateShift() {
    // Small random shift for mock GPS
    return (DateTime.now().millisecond / 100000);
  }
}
