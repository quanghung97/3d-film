import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:isar_community/isar.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/core/storage/installation_id.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_muhurta_cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final packageConfig =
        jsonDecode(await File('.dart_tool/package_config.json').readAsString())
            as Map<String, dynamic>;
    final packages = packageConfig['packages'] as List<dynamic>;
    final package = packages.cast<Map<String, dynamic>>().firstWhere(
      (entry) => entry['name'] == 'isar_community_flutter_libs',
    );
    final packageRoot = Directory.fromUri(
      Uri.parse(package['rootUri'] as String),
    );
    final libraryRelativePath = switch (true) {
      _ when Platform.isMacOS => 'macos/libisar.dylib',
      _ when Platform.isLinux => 'linux/libisar.so',
      _ when Platform.isWindows => 'windows/libisar.dll',
      _ => throw UnsupportedError('Unsupported Isar test platform'),
    };
    final library = File(
      '${packageRoot.path}${Platform.pathSeparator}$libraryRelativePath',
    );
    await Isar.initializeIsarCore(libraries: {Abi.current(): library.path});
  });

  test(
    'registers InstallationId before resolving the auth repository',
    () async {
      final directory = await Directory.systemTemp.createTemp('lifelight-di-');
      const pathProviderChannel = MethodChannel(
        'plugins.flutter.io/path_provider',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            pathProviderChannel,
            (call) async => directory.path,
          );
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(pathProviderChannel, null),
      );

      await configureDependencies();
      addTearDown(() async {
        await sl<Isar>().close(deleteFromDisk: true);
        await sl.reset();
        await directory.delete(recursive: true);
      });

      expect(sl<InstallationId>(), isA<InstallationId>());
      expect(sl<IAuthRepository>(), isA<IAuthRepository>());
      // The Calendar tab's hours are created from the container at the Home
      // route; a missing registration crashes the tab on first build.
      expect(sl.isRegistered<CalendarMuhurtaCubit>(), isTrue);
    },
  );
}
