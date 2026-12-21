import 'package:flutter/foundation.dart';

/// Stable widget keys for the Film tab and its WebView.
abstract final class FilmKey {
  static const header = ValueKey<String>('film.header');
  static const overview = ValueKey<String>('film.overview');
  static const reading = ValueKey<String>('film.reading');
  static const readingSurface = ValueKey<String>('film.readingSurface');
  static const readingTitle = ValueKey<String>('film.readingTitle');
  static const readingPlacement = ValueKey<String>('film.readingPlacement');
  static const nextReading = ValueKey<String>('film.nextReading');
  static const replayReading = ValueKey<String>('film.replayReading');
  static const readingCaption = ValueKey<String>('film.readingCaption');
  static const imageInformation = ValueKey<String>('film.imageInformation');
  static const imageInformationLabel = ValueKey<String>(
    'film.imageInformationLabel',
  );
  static const play = ValueKey<String>('film.play');
  static const playStatus = ValueKey<String>('film.playStatus');
  static const playLoading = ValueKey<String>('film.playLoading');
  static const playProgress = ValueKey<String>('film.playProgress');
  static const generationErrorToast = ValueKey<String>(
    'film.generationErrorToast',
  );
  static const playbackToast = ValueKey<String>('film.playbackToast');
  static const englishFallback = ValueKey<String>('film.englishFallback');
  static const allReadings = ValueKey<String>('film.allReadings');
  static const aspectToggle = ValueKey<String>('film.aspectToggle');
  static const ask = ValueKey<String>('film.ask');
  static const tools = ValueKey<String>('film.tools');
  static const settings = ValueKey<String>('film.settings');
  static const exploreSheet = ValueKey<String>('film.exploreSheet');
  static const exploreClose = ValueKey<String>('film.exploreClose');

  /// Reserved for regression checks that keep the retired filter out of Explore.
  static const exploreTools = ValueKey<String>('film.exploreTools');
  static const exploreList = ValueKey<String>('film.exploreList');

  /// Reserved to verify the retired overview button stays out of Explore.
  static const exploreOverviewFilm = ValueKey<String>(
    'film.exploreOverviewFilm',
  );
  static const exploreFirstGroupTitle = ValueKey<String>(
    'film.exploreFirstGroupTitle',
  );
  static const creditsSheet = ValueKey<String>('film.creditsSheet');
  static const creditsList = ValueKey<String>('film.creditsList');
  static const creditsClose = ValueKey<String>('film.creditsClose');
  static const creditsTitle = ValueKey<String>('film.creditsTitle');
  static const settingsVoice = ValueKey<String>('film.settingsVoice');
  static const settingsStyle = ValueKey<String>('film.settingsStyle');
  static const settingsBack = ValueKey<String>('film.settingsBack');
  static const preferenceCarousel = ValueKey<String>('film.preferenceCarousel');
  static const preferenceSheet = ValueKey<String>('film.preferenceSheet');
  static const preferenceBackdrop = ValueKey<String>('film.preferenceBackdrop');
  static const preferenceChange = ValueKey<String>('film.preferenceChange');
  static const preferenceClose = ValueKey<String>('film.preferenceClose');
  static const preferenceProgress = ValueKey<String>('film.preferenceProgress');
  static ValueKey<String> preferenceOption(String id) =>
      ValueKey('film.preferenceOption.$id');
  static const exitFocus = ValueKey<String>('film.exitFocus');
  static const eventDetail = ValueKey<String>('film.eventDetail');
  static const eventDetailSurface = ValueKey<String>('film.eventDetailSurface');
  static const eventDetailBack = ValueKey<String>('film.eventDetailBack');
  static const eventDetailToggle = ValueKey<String>('film.eventDetailToggle');
  static const eventDetailPreview = ValueKey<String>('film.eventDetailPreview');
  static const eventDetailStory = ValueKey<String>('film.eventDetailStory');
  static ValueKey<String> eventDetailTopic(String id) =>
      ValueKey('film.eventDetailTopic.$id');
  static const eventDetailShimmer = ValueKey<String>('film.eventDetailShimmer');
  static const eventDetailPlay = ValueKey<String>('film.eventDetailPlay');
  static const eventDetailAsk = ValueKey<String>('film.eventDetailAsk');
  static const eventDetailRetry = ValueKey<String>('film.eventDetailRetry');
  static const upcomingBack = ValueKey<String>('film.upcomingBack');
  static const skyPanel = ValueKey<String>('film.skyPanel');
  static const upcomingPanel = ValueKey<String>('film.upcomingPanel');
  static const viewOverview = ValueKey<String>('film.viewOverview');
  static ValueKey<String> readingEntry(String id) =>
      ValueKey('film.readingEntry.$id');
  static ValueKey<String> eventEntry(String id) =>
      ValueKey('film.eventEntry.$id');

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
  static const voiceTool = ValueKey<String>('film.voiceTool');
  static const voiceName = ValueKey<String>('film.voiceName');
  static const voiceStatus = ValueKey<String>('film.voiceStatus');
  static const voiceDownload = ValueKey<String>('film.voiceDownload');
  static const voiceCancel = ValueKey<String>('film.voiceCancel');
  static const voicePreview = ValueKey<String>('film.voicePreview');
  static const voiceRemove = ValueKey<String>('film.voiceRemove');
  static const voiceClose = ValueKey<String>('film.voiceClose');
}
