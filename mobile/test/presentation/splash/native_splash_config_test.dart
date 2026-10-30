import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('iOS launch and generator share the new full-screen Figma artwork', () {
    final config = File('flutter_native_splash.yaml').readAsStringSync();
    expect(config, contains('background_image_ios: "assets/splash_ios.png"'));
    final storyboard = File(
      'ios/Runner/Base.lproj/LaunchScreen.storyboard',
    ).readAsStringSync();
    expect(storyboard, contains('launchScreen="YES"'));
    expect(storyboard, contains('contentMode="scaleAspectFill"'));
    expect(storyboard, contains('red="0.023529411764705882"'));
    expect(File('assets/splash_ios.png').existsSync(), isTrue);
  });
}
