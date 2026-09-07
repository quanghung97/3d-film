import 'package:lifelight/shared/extensions/num_extensions.dart';

/// Central formatting extensions for [DateTime]. All display/wire date
/// formatting goes through here — never inline `padLeft`/manual
/// interpolation at a call site (see skill `flutter-apply-code-conventions`,
/// `date-time-formatting.md`).
extension DateTimeX on DateTime {
  /// Wire format `yyyy-MM-dd`, e.g. `DateTime(2026, 3, 5)` → `"2026-03-05"`.
  String get toYYYYMMDD {
    final y = year.toString().padLeft(4, '0');
    final m = month.toTwoDigits;
    final d = day.toTwoDigits;
    return '$y-$m-$d';
  }

  /// This date as `dd/MM/yyyy`, e.g. `DateTime(2026, 1, 2)` → `"02/01/2026"`.
  String get toDDMMYYYY {
    final d = day.toTwoDigits;
    final m = month.toTwoDigits;
    final y = year.toString();
    return '$d/$m/$y';
  }

  /// This time-of-day as 24h `HH:mm`, e.g. `DateTime(..., 9, 7)` → `"09:07"`.
  String get toHHMM => '${hour.toTwoDigits}:${minute.toTwoDigits}';
}
