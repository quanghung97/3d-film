enum FilmView { overview, opening, reading, closing, sky, upcoming }

enum FilmPlayStatus {
  pending,
  preparing,
  ready,
  failed,
  unavailable;

  bool get canStart => this == preparing || this == ready;
}

enum FilmAction {
  frame,
  play,
  replayFilm,
  playOverview,
  retryFilm,
  overview,
  readings,
  reading,
  previous,
  next,
  holdReading,
  replayReading,
  speed,
  aspects,
  mute,
  focus,
  sky,
  chart,
  skyNow,
  skyDate,
  skySeek,
  skyPreview,
  skyPlay,
  skyLoad,
  skyRetry,
  skyPlanet,
  upcoming,
  openUpcomingEvent,
  upcomingBack,
  upcomingRetry,
  event,
  topic,
  eventScene,
  eventPlay,
  voice,
  credits,
  ask,
  skipClosing,
}

typedef FilmCommand = void Function(FilmAction action, [Object? value]);

/// Read-only projection of the current scene, owned by the WebView engine.
final class FilmUiState {
  const FilmUiState(this.data);

  final FilmUiData data;

  FilmView get view => switch (data.text('view')) {
    'opening' => FilmView.opening,
    'reading' => FilmView.reading,
    'closing' => FilmView.closing,
    'sky' => FilmView.sky,
    'upcoming' => FilmView.upcoming,
    _ => FilmView.overview,
  };

  bool get focused => data.flag('focused');
  bool get active => data.flag('active');
  bool get playing => data.flag('playing');
  bool get englishFallback => data.flag('englishFallback');
  FilmPlayStatus get playStatus => switch (data.text('playStatus')) {
    'idle' || 'pending' => FilmPlayStatus.pending,
    'preparing' => FilmPlayStatus.preparing,
    'ready' => FilmPlayStatus.ready,
    'failed' => FilmPlayStatus.failed,
    _ => FilmPlayStatus.unavailable,
  };
  FilmUiData get labels => data.object('labels');
}

typedef FilmUiData = Map<String, dynamic>;

extension FilmUiDataRead on FilmUiData {
  String text(String key) => this[key] is String ? this[key] as String : '';
  bool flag(String key) => this[key] == true;
  num? number(String key) => this[key] is num ? this[key] as num : null;
  FilmUiData object(String key) => switch (this[key]) {
    final FilmUiData object => object,
    _ => const {},
  };
  Iterable<FilmUiData> objects(String key) => switch (this[key]) {
    final List<dynamic> entries => entries.whereType<FilmUiData>(),
    _ => const [],
  };
}
