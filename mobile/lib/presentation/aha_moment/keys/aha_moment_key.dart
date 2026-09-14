import 'package:flutter/foundation.dart';

/// Stable widget keys for the static first-reading screen.
abstract final class AhaMomentKey {
  static const screen = ValueKey<String>('ahaMoment.screen');
  static const eyebrow = ValueKey<String>('ahaMoment.eyebrow');
  static const title = ValueKey<String>('ahaMoment.title');
  static const card = ValueKey<String>('ahaMoment.card');
  static const cardTitle = ValueKey<String>('ahaMoment.cardTitle');
  static const content = ValueKey<String>('ahaMoment.content');
  static const continueButton = ValueKey<String>('ahaMoment.continueButton');
}
