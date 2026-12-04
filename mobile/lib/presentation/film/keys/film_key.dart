import 'package:flutter/foundation.dart';

/// Stable widget keys for the Film tab and its WebView.
abstract final class FilmKey {
  /// Routes system Back to the active in-Film panel.
  static const backScope = ValueKey<String>('film.backScope');

  /// The mounted Film screen.
  static const screen = ValueKey<String>('film.screen');

  /// The embedded web content.
  static const webView = ValueKey<String>('film.webView');

  /// Loading indicator shown while the bundled film page opens.
  static const loading = ValueKey<String>('film.loading');

  /// Retry action shown if the bundled film page cannot open.
  static const retryButton = ValueKey<String>('film.retryButton');

  /// Copy shown when the user's chart is not available yet.
  static const chartUnavailable = ValueKey<String>('film.chartUnavailable');

  /// Failure copy shown when Film or chart data could not load.
  static const loadError = ValueKey<String>('film.loadError');

  static const voiceSheet = ValueKey<String>('film.voiceSheet');
  static const voiceName = ValueKey<String>('film.voiceName');
  static const voiceStatus = ValueKey<String>('film.voiceStatus');
  static const voiceDownload = ValueKey<String>('film.voiceDownload');
  static const voiceCancel = ValueKey<String>('film.voiceCancel');
  static const voicePreview = ValueKey<String>('film.voicePreview');
  static const voiceRemove = ValueKey<String>('film.voiceRemove');
  static const voiceClose = ValueKey<String>('film.voiceClose');
}
