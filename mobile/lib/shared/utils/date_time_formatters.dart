/// Central formatting extensions for durations.
///
/// All duration/countdown formatting goes through here so the padding logic
/// lives in one place; call sites never inline `padLeft`.
library;

import 'package:lifelight/shared/extensions/num_extensions.dart';

extension DurationFormatX on Duration {
  /// This duration as `mm:ss`, e.g. `Duration(minutes: 25, seconds: 3)` →
  /// `"25:03"`. Minutes are the total minutes (not clamped to 60), so a
  /// 90-minute duration reads `"90:00"`.
  String get toMmSs {
    final minutes = inMinutes;
    final seconds = inSeconds % 60;
    return '${minutes.toTwoDigits}:${seconds.toTwoDigits}';
  }

  /// This duration as `dd:hh:mm:ss`, omitting leading zero components:
  /// days shown only if non-zero, hours shown if non-zero or days present.
  String get toDDDDHHmmSs {
    final days = inDays;
    final hours = inHours % 24;
    final minutes = inMinutes % 60;
    final seconds = inSeconds % 60;
    final daysStr = days > 0 ? '${days.toTwoDigits}:' : '';
    final hoursStr = (hours > 0 || days > 0) ? '${hours.toTwoDigits}:' : '';
    return '$daysStr$hoursStr${minutes.toTwoDigits}:${seconds.toTwoDigits}';
  }

  String get toHHMMSS {
    final hours = inHours;
    final minutes = inMinutes % 60;
    final seconds = inSeconds % 60;
    return '${hours.toTwoDigits}:${minutes.toTwoDigits}:${seconds.toTwoDigits}';
  }
}
