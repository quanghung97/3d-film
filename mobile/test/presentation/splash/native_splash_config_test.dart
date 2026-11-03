import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Android launch matches the supplied image background, including Android 12',
    () {
      final config = File('flutter_native_splash.yaml').readAsStringSync();
      expect(config, contains('color_android: "#1A1A1A"'));
      expect(config, contains('color: "#1A1A1A"'));
      expect(config, contains('image_android: "assets/android_splash.png"'));
      expect(config, contains('image: "assets/android_splash_android12.png"'));
      expect(config, isNot(contains('background_image:')));
    },
  );
  test('iOS launch and generator share the new full-screen Figma artwork', () {
    final config = File('flutter_native_splash.yaml').readAsStringSync();
    expect(config, contains('background_image_ios: "assets/splash_ios.png"'));
    final storyboard = File(
      'ios/Runner/Base.lproj/LaunchScreen.storyboard',
    ).readAsStringSync();
    expect(storyboard, contains('launchScreen="YES"'));
    expect(storyboard, isNot(contains('image="LaunchImage"')));
    expect(storyboard, contains('contentMode="scaleAspectFill"'));
    expect(storyboard, contains('red="0.023529411764705882"'));
    expect(File('assets/splash_ios.png').existsSync(), isTrue);
    expect(config, contains('ios: true'));
    // PNG IHDR color type 6 retains alpha in the full-screen overlay.
    expect(
      File(
        'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png',
      ).readAsBytesSync()[25],
      6,
    );
    expect(
      File('assets/splash_ios.png').readAsBytesSync(),
      File(
        'ios/Runner/Assets.xcassets/LaunchBackground.imageset/background.png',
      ).readAsBytesSync(),
    );
  });
}
