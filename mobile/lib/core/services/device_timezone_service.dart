import 'package:flutter/services.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/logging/app_talker.dart';

@lazySingleton
class DeviceTimezoneService {
  Future<String?> getCurrentTimezone() async {
    try {
      return (await FlutterTimezone.getLocalTimezone()).identifier;
    } on PlatformException catch (error, stackTrace) {
      appTalker.warning('Failed to read device timezone', error, stackTrace);
      return null;
    } on MissingPluginException catch (error, stackTrace) {
      appTalker.warning(
        'Device timezone plugin unavailable',
        error,
        stackTrace,
      );
      return null;
    }
  }
}
