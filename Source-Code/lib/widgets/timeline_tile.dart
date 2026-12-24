import 'package:flutter/material.dart';
import '../extensions/pet_health_extensions.dart';

class TimelineTile extends StatelessWidget {
  final DateTime date;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final bool hasAttachment;

  const TimelineTile({
    super.key,
    required this.date,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.hasAttachment = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: accentColor.withOpacity(0.14),
        child: Icon(icon, color: accentColor),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('${date.shortDate} • $subtitle'),
      trailing: hasAttachment ? const Icon(Icons.attach_file, size: 18) : null,
    );
  }
}
