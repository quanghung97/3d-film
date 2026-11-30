import 'package:flutter/foundation.dart';

/// Stable keys for the Astara 3D experience and its testable controls.
abstract final class Astara3dKey {
  static const screen = ValueKey<String>('astara3d.screen');
  static const fullscreen = ValueKey<String>('astara3d.fullscreen');
  static const uiEvidenceBoundary = ValueKey<String>(
    'astara3d.uiEvidenceBoundary',
  );
  static const toolbarBackdrop = ValueKey<String>('astara3d.toolbarBackdrop');
  static const bottomHudGradient = ValueKey<String>(
    'astara3d.bottomHudGradient',
  );
  static const bottomHudGradientPointer = ValueKey<String>(
    'astara3d.bottomHudGradientPointer',
  );
  static const back = ValueKey<String>('astara3d.back');
  static const skipOpening = ValueKey<String>('astara3d.skipOpening');
  static const birthClock = ValueKey<String>('astara3d.birthClock');
  static const birthClockTime = ValueKey<String>('astara3d.birthClockTime');
  static const birthClockDate = ValueKey<String>('astara3d.birthClockDate');
  static const birthClockIcon = ValueKey<String>('astara3d.birthClockIcon');
  static const filmMode = ValueKey<String>('astara3d.filmMode');
  static const exploreMode = ValueKey<String>('astara3d.exploreMode');
  static const scene = ValueKey<String>('astara3d.scene');
  static const caption = ValueKey<String>('astara3d.caption');
  static const selectionDetails = ValueKey<String>('astara3d.selectionDetails');
  static const transitLegend = ValueKey<String>('astara3d.transitLegend');
  static const transitLoading = ValueKey<String>('astara3d.transitLoading');
  static const transitUnavailable = ValueKey<String>(
    'astara3d.transitUnavailable',
  );
  static const retryTransits = ValueKey<String>('astara3d.retryTransits');
  static const transitLayerToggle = ValueKey<String>(
    'astara3d.transitLayerToggle',
  );
  static const dashaLayerToggle = ValueKey<String>('astara3d.dashaLayerToggle');
  static const transitTimelineAction = ValueKey<String>(
    'astara3d.transitTimelineAction',
  );
  static const transitTimelinePanel = ValueKey<String>(
    'astara3d.transitTimelinePanel',
  );
  static const transitTimelineSeek = ValueKey<String>(
    'astara3d.transitTimelineSeek',
  );
  static const transitTimelinePlayPause = ValueKey<String>(
    'astara3d.transitTimelinePlayPause',
  );
  static const transitTimelineSpeed = ValueKey<String>(
    'astara3d.transitTimelineSpeed',
  );
  static const transitTimelineClose = ValueKey<String>(
    'astara3d.transitTimelineClose',
  );
  static ValueKey<String> transitTimelineSpeedOption(int speed) =>
      ValueKey<String>('astara3d.transitTimelineSpeed.$speed');
  static const transitDatePicker = ValueKey<String>(
    'astara3d.transitDatePicker',
  );
  static const transitLiveAction = ValueKey<String>(
    'astara3d.transitLiveAction',
  );
  static const transitBodyPicker = ValueKey<String>(
    'astara3d.transitBodyPicker',
  );
  static const transitBodyList = ValueKey<String>('astara3d.transitBodyList');
  static ValueKey<String> transitBodyOption(String targetId) =>
      ValueKey<String>('astara3d.transitBodyOption.$targetId');
  static ValueKey<String> chartTargetOption(String targetId) =>
      ValueKey<String>('astara3d.chartTargetOption.$targetId');
  static const chartTargetList = ValueKey<String>('astara3d.chartTargetList');
  static const nakshatraPicker = ValueKey<String>('astara3d.nakshatraPicker');
  static const nakshatraList = ValueKey<String>('astara3d.nakshatraList');
  static ValueKey<String> nakshatraOption(int index) =>
      ValueKey<String>('astara3d.nakshatraOption.$index');
  static const selectionTitle = ValueKey<String>('astara3d.selectionTitle');
  static ValueKey<String> selectionFact(String fieldId) =>
      ValueKey<String>('astara3d.selectionFact.$fieldId');
  static const playPause = ValueKey<String>('astara3d.playPause');
  static const soundToggle = ValueKey<String>('astara3d.soundToggle');
  static const seek = ValueKey<String>('astara3d.seek');
  static const retry = ValueKey<String>('astara3d.retry');
  static const emptyState = ValueKey<String>('astara3d.emptyState');
  static const emptyMessage = ValueKey<String>('astara3d.emptyMessage');
  static const errorState = ValueKey<String>('astara3d.errorState');
  static const errorMessage = ValueKey<String>('astara3d.errorMessage');
  static const createChart = ValueKey<String>('astara3d.createChart');
  static const sceneError = ValueKey<String>('astara3d.sceneError');
  static const sceneRetry = ValueKey<String>('astara3d.sceneRetry');
  static const contentScroll = ValueKey<String>('astara3d.contentScroll');
  static const loadingIndicator = ValueKey<String>('astara3d.loadingIndicator');
  static const overview = ValueKey<String>('astara3d.overview');
  static ValueKey<String> focusStep(String targetId) =>
      ValueKey<String>('astara3d.focusStep.$targetId');
  static const exploreMenu = ValueKey<String>('astara3d.exploreMenu');
  static const chartTargetPickerAction = ValueKey<String>(
    'astara3d.chartTargetPickerAction',
  );
  static const ready = ValueKey<String>('astara3d.ready');
  static const assetCredits = ValueKey<String>('astara3d.assetCredits');
  static const assetCreditsBody = ValueKey<String>('astara3d.assetCreditsBody');
  static const assetCreditsButton = ValueKey<String>(
    'astara3d.assetCreditsButton',
  );
  static const loading = ValueKey<String>('astara3d.loading');
  static const testSelectSun = ValueKey<String>('astara3d.testSelectSun');
  static const testSelectAscendant = ValueKey<String>(
    'astara3d.testSelectAscendant',
  );
  static const testSelectHouse = ValueKey<String>('astara3d.testSelectHouse');
  static const testSelectAspect = ValueKey<String>('astara3d.testSelectAspect');
  static const testSelectAries = ValueKey<String>('astara3d.testSelectAries');
  static const testSelectTaurus = ValueKey<String>('astara3d.testSelectTaurus');
  static const testSceneError = ValueKey<String>('astara3d.testSceneError');
  static const testOpenFullscreen = ValueKey<String>(
    'astara3d.testOpenFullscreen',
  );
}
