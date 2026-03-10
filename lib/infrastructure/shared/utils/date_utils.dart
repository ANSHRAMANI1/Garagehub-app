import 'package:intl/intl.dart';

class DateUtil {
  static convertDate(String date) {
    DateTime utcDateTime = DateTime.parse(date);
    DateTime localDateTime = utcDateTime.toLocal();

    String formattedDate = DateFormat("dd/MM/yyyy").format(localDateTime);
    return formattedDate;
  }

  static convertDateTime(String date) {
    DateTime utcDateTime = DateTime.parse(date);
    DateTime localDateTime = utcDateTime.toLocal();
    String formattedDate = DateFormat("dd/MM/yyyy hh:mm a").format(localDateTime);
    return formattedDate;
  }
}
