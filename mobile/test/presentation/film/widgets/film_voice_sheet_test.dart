import 'dart:io';

import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/data/film/film_voice_pack_store.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/widgets/film_voice_sheet.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('offers the Vietnamese download, then preview and removal', (
    tester,
  ) async {
    final pack = _Pack();
    var previews = 0;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        autoRebuild: false,
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: FilmVoiceSheet(
              pack: pack,
              onPreview: () async {
                previews++;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final download = find.byKey(FilmKey.voiceDownload);
    expect(download, findsOneWidget);
    expect(find.byKey(FilmKey.voicePreview), findsNothing);

    await tester.tap(download);
    await tester.pumpAndSettle();
    expect(pack.installed, isTrue);
    expect(download, findsNothing);
    await tester.tap(find.byKey(FilmKey.voicePreview));
    await tester.pumpAndSettle();
    expect(previews, 1);

    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(find.byKey(FilmKey.voiceStatus), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(FilmKey.voiceRemove));
    await tester.pumpAndSettle();
    expect(pack.installed, isFalse);
    expect(download, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the matching voice and download size in Spanish', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        autoRebuild: false,
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: FilmVoiceSheet(
              pack: _Pack(locale: 'es'),
              onPreview: () async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final name = tester.widget<Text>(find.byKey(FilmKey.voiceName));
    expect(name.data, 'Alex · Español');
    final status = tester.widget<Text>(find.byKey(FilmKey.voiceStatus));
    expect(status.data, 'Descarga 15,1 MB para usar esta voz sin conexión.');
    expect(find.byKey(FilmKey.voiceDownload), findsOneWidget);
  });

  testWidgets('offers the bundled English voice immediately for preview', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync(
      'film_nano_voice_sheet_',
    );
    addTearDown(() => directory.deleteSync(recursive: true));
    var previews = 0;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        autoRebuild: false,
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: FilmVoiceSheet(
              pack: FilmVoicePackStore(
                locale: 'en',
                directory: () async => directory,
              ),
              onPreview: () async => previews++,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(FilmKey.voiceName)).data,
      'Eleanor · English',
    );
    expect(
      tester.widget<Text>(find.byKey(FilmKey.voiceStatus)).data,
      'Ready for your next Film playback.',
    );
    expect(find.byKey(FilmKey.voiceDownload), findsNothing);
    expect(find.byKey(FilmKey.voiceRemove), findsNothing);
    final preview = find.byKey(FilmKey.voicePreview);
    expect(preview, findsOneWidget);
    await tester.tap(preview);
    await tester.pumpAndSettle();
    expect(previews, 1);
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(preview, findsOneWidget);
    expect(find.byKey(FilmKey.voiceRemove), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

final class _Pack extends FilmVoicePackStore {
  _Pack({super.locale}) : super(directory: () async => Directory.systemTemp);

  bool installed = false;

  @override
  int get downloadBytes => 15078535;

  @override
  Future<bool> isInstalled() async => installed;

  @override
  Future<void> install({
    required CancelToken cancelToken,
    required void Function(int bytes) onProgress,
  }) async => installed = true;

  @override
  Future<void> remove() async => installed = false;
}
