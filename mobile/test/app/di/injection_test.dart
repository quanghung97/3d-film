import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/services.dart';
import 'package:isar_community/isar.dart';
import 'package:astara/app/di/injection.dart';
import 'package:astara/core/storage/installation_id.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_muhurta_cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();

  setUpAll(() async {
    await Firebase.initializeApp();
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
      final directory = await Directory.systemTemp.createTemp('astara-di-');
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
      expect(sl<AuthBloc>(), isA<AuthBloc>());
      expect(sl<IJournalRepository>(), isA<IJournalRepository>());
      addTearDown(sl<AuthBloc>().close);
      // The Calendar tab's hours are created from the container at the Home
      // route; a missing registration crashes the tab on first build.
      expect(sl.isRegistered<CalendarMuhurtaCubit>(), isTrue);
    },
  );
}
