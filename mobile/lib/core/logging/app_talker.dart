import 'dart:developer' as developer show log;

import 'package:flutter/foundation.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Console output for the IDE (`dart:developer.log` on Apple platforms,
/// `debugPrint` elsewhere).
void _consoleOutput(String message) {
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
    case TargetPlatform.macOS:
      developer.log(message, name: 'Talker');
    default:
      debugPrint(message);
  }
}

/// Single [Talker] instance for the whole app.
///
/// Every log message, HTTP timeline, and exception flows through here so the
/// in-app debug screen (`TalkerScreen`, mount it behind a dev/QA gate) and
/// crash reporting share one data source.
final Talker appTalker = TalkerFlutter.init(
  logger: TalkerLogger(
    output: _consoleOutput,
    // `enableColors: !kReleaseMode` only looks redundant to the analyzer
    // because it evaluates kReleaseMode as false here; a Release build
    // flips this to false and disables ANSI colors.
    // ignore: avoid_redundant_argument_values
    settings: TalkerLoggerSettings(enableColors: !kReleaseMode),
  ),
);
