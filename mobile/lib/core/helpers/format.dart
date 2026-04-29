import 'package:intl/intl.dart';

class Format {
  static final _datetime = DateFormat('EEE, MMM d • h:mm a');
  static final _time = DateFormat('h:mm a');

  static String dateTime(DateTime d) => _datetime.format(d.toLocal());
  static String time(DateTime d) => _time.format(d.toLocal());
  static String distance(double km) =>
      km < 1 ? '${(km * 1000).round()} m' : '${km.toStringAsFixed(1)} km';
}
