import 'package:flutter/foundation.dart';

/// Stable widget keys for the first-reading carousel.
abstract final class AhaMomentKey {
  static const screen = ValueKey<String>('ahaMoment.screen');
  static const eyebrow = ValueKey<String>('ahaMoment.eyebrow');
  static const title = ValueKey<String>('ahaMoment.title');
  static const card = ValueKey<String>('ahaMoment.card');
  static const cardTitle = ValueKey<String>('ahaMoment.cardTitle');
  static const content = ValueKey<String>('ahaMoment.content');
  static const continueButton = ValueKey<String>('ahaMoment.continueButton');
  static const carousel = ValueKey<String>('ahaMoment.carousel');
  static const pageIndicator = ValueKey<String>('ahaMoment.pageIndicator');
  static const loading = ValueKey<String>('ahaMoment.loading');
  static const retryButton = ValueKey<String>('ahaMoment.retryButton');
  static const emptyState = ValueKey<String>('ahaMoment.emptyState');

  static ValueKey<String> signatureCard(String id) =>
      ValueKey<String>('ahaMoment.signature.$id');
  static ValueKey<String> signatureScroll(String id) =>
      ValueKey<String>('ahaMoment.signature.$id.scroll');
  static ValueKey<String> signatureTitle(String id) =>
      ValueKey<String>('ahaMoment.signature.$id.title');
  static ValueKey<String> signatureContent(String id) =>
      ValueKey<String>('ahaMoment.signature.$id.content');
  static ValueKey<String> signatureQuestion(String id) =>
      ValueKey<String>('ahaMoment.signature.$id.question');
}
