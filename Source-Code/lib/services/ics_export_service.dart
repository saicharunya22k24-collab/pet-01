import 'package:intl/intl.dart';

class IcsExportService {
  static String buildBoosterEvent({
    required String uid,
    required String petName,
    required String title,
    required DateTime dueDate,
  }) {
    final day = DateFormat('yyyyMMdd').format(dueDate);
    final stamp =
        DateFormat("yyyyMMdd'T'HHmmss'Z'").format(DateTime.now().toUtc());
    return '''
BEGIN:VCALENDAR
VERSION:2.0
PRODID:-//Pet Health Passport//EN
BEGIN:VEVENT
UID:$uid@pethealthpassport
DTSTAMP:$stamp
DTSTART;VALUE=DATE:$day
SUMMARY:$petName - $title
DESCRIPTION:Automatic reminder from Pet Health Passport.
BEGIN:VALARM
TRIGGER:-P7D
ACTION:DISPLAY
DESCRIPTION:$petName - $title due in 7 days
END:VALARM
END:VEVENT
END:VCALENDAR
'''.trim();
  }
}
