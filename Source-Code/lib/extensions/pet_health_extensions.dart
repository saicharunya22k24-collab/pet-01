import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/allergy.dart';
import '../models/deworming.dart';
import '../models/pet.dart';
import '../models/vaccination.dart';
import '../theme/app_theme.dart';

enum ComplianceStatus { upToDate, dueSoon, overdue }

extension PetDisplayX on Pet {
  String get ageLabel {
    final now = DateTime.now();
    int years = now.year - dateOfBirth.year;
    int months = now.month - dateOfBirth.month;
    if (now.day < dateOfBirth.day) months--;
    if (months < 0) {
      years--;
      months += 12;
    }
    if (years <= 0) return '$months mo';
    if (months == 0) return '$years yr';
    return '$years yr $months mo';
  }

  String get formattedMicrochip {
    final raw = (microchipNumber ?? '').replaceAll(RegExp(r'\s+'), '');
    if (raw.isEmpty) return 'Not microchipped';
    final buf = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      if (i > 0 && i % 3 == 0) buf.write(' ');
      buf.write(raw[i]);
    }
    return buf.toString();
  }
}

extension DateTimeHealthX on DateTime {
  String get shortDate => DateFormat('dd MMM yyyy').format(this);

  int get daysFromToday {
    final today = DateTime.now();
    final a = DateTime(today.year, today.month, today.day);
    final b = DateTime(year, month, day);
    return b.difference(a).inDays;
  }

  ComplianceStatus get dueStatus {
    final days = daysFromToday;
    if (days < 0) return ComplianceStatus.overdue;
    if (days <= 30) return ComplianceStatus.dueSoon;
    return ComplianceStatus.upToDate;
  }
}

extension VaccinationStatusX on VaccinationRecord {
  ComplianceStatus get status => nextDueDate.dueStatus;

  String get statusLabel {
    final days = nextDueDate.daysFromToday;
    if (days < 0) return 'Overdue by ${days.abs()}d';
    if (days == 0) return 'Due today';
    if (days <= 30) return 'Due in ${days}d';
    return 'Up to date';
  }
}

extension DewormingStatusX on DewormingRecord {
  ComplianceStatus get status => nextDueDate.dueStatus;
}

extension ComplianceColorX on ComplianceStatus {
  Color get color => switch (this) {
        ComplianceStatus.upToDate => AppColors.safe,
        ComplianceStatus.dueSoon => AppColors.dueSoon,
        ComplianceStatus.overdue => AppColors.overdue,
      };

  String get label => switch (this) {
        ComplianceStatus.upToDate => 'Up to date',
        ComplianceStatus.dueSoon => 'Due soon',
        ComplianceStatus.overdue => 'Overdue',
      };
}

extension AllergySeverityX on AllergySeverity {
  Color get badgeColor => switch (this) {
        AllergySeverity.mild => AppColors.info,
        AllergySeverity.moderate => AppColors.dueSoon,
        AllergySeverity.severe => AppColors.overdue,
        AllergySeverity.anaphylactic => AppColors.criticalAllergy,
      };

  String get label => name.toUpperCase();
}
