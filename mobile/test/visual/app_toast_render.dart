// Visual-capture harness for the AppToast Figma handoff: renders one variant
// to a PNG so it can be cropped and diffed against the Figma export.
// Run once per variant (see `toastVariant` below):
//   flutter test test/visual/app_toast_render.dart --dart-define=toastVariant=error
// Writes .ui-workspace/app_toast/app_screenshots/variant_<type>.png.
// Not an acceptance test — behavior lives in test/common/widgets/toast/.
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart' show svg;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Figma card width. The margin only has to keep the card off the canvas edge:
/// the comparison crops to the card's own opaque bounds, so the shadow bleed
/// is excluded either way.
const _cardWidth = 370.0;
const _shadowMargin = 10.0;

const _boundary = ValueKey<String>('appToast.captureBoundary');

void main() {
  setUpAll(() async {
    final loader = FontLoader('Lora')
      ..addFont(
        File(
          'assets/fonts/Lora-Variable.ttf',
        ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
      );
    await loader.load();
  });

  testWidgets('renders the selected variant to a PNG', (tester) async {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 2;
    // Must be the full design canvas: ScreenUtil's `.r` takes the min of the
    // width and height scale factors, so a short viewport silently shrinks
    // every padding and makes the capture disagree with the real app.
    view.physicalSize = const Size(390 * 2, 844 * 2);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });

    // Capturing more than one variant per process hangs the binding (the SVG
    // decode keeps scheduling frames across the second pumpWidget), so each
    // variant is rendered in its own run.
    const selected = String.fromEnvironment(
      'toastVariant',
      defaultValue: 'success',
    );
    for (final type in AppToastType.values.where((t) => t.name == selected)) {
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            theme: AppTheme.vedic,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            debugShowCheckedModeBanner: false,
            home: Align(
              alignment: Alignment.topLeft,
              heightFactor: 1,
              child: RepaintBoundary(
                key: _boundary,
                child: Padding(
                  padding: const EdgeInsets.all(_shadowMargin),
                  // mainAxisSize.min so the card hugs its content height the
                  // way the overlay entry does, instead of filling the view.
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: _cardWidth,
                        child: AppToast(
                          title: _title(type),
                          message: _message(type),
                          type: type,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      // SVG decoding resolves asynchronously; pump a bounded number of frames
      // to let it land. pumpAndSettle would hang here — the decode keeps
      // scheduling frames, so there is never a quiet frame to settle on.
      for (var frame = 0; frame < 8; frame++) {
        await tester.pump(const Duration(milliseconds: 32));
      }

      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(_boundary),
      );
      final image = boundary.toImageSync(pixelRatio: 2);
      final bytes = await image.toByteData(format: ImageByteFormat.png);
      // Undisposed images keep the test binding alive to its timeout.
      image.dispose();

      final file = File(
        '../.ui-workspace/app_toast/app_screenshots/variant_${type.name}.png',
      )..parent.createSync(recursive: true);
      file.writeAsBytesSync(bytes!.buffer.asUint8List());

      expect(file.existsSync(), isTrue);
    }

    // The SVG cache retains decoded pictures past the test, which otherwise
    // keeps the binding alive until the timeout. Clear it once, at the end:
    // clearing between variants strands the in-flight decode instead.
    svg.cache.clear();
  });
}

String _title(AppToastType type) => switch (type) {
  AppToastType.success => 'Vận Trình Khởi Sắc',
  AppToastType.error => 'Nghịch Hành Cản Trở',
  AppToastType.warning => 'Góc Chiếu Xung Khắc',
  AppToastType.info => 'Kỳ Trăng Tròn Tiếp Theo',
};

String _message(AppToastType type) => switch (type) {
  AppToastType.success =>
    'Cung Mặt Trời của bạn đã chuyển dịch qua góc tốt lành. Năng lượng sáng '
        'tạo và may mắn đang gia tăng rõ rệt.',
  AppToastType.error => 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
  AppToastType.warning =>
    'Sao Hỏa đang tạo góc vuông khó khăn với vị trí sao chủ quản. Nên giữ tâm '
        'thế bình tĩnh, tránh xung đột không đáng có.',
  AppToastType.info =>
    'Trăng Tròn tại cung Song Tử sẽ diễn ra sau 3 ngày nữa. Thời điểm tuyệt '
        'vời để thiền định và giải phóng năng lượng trì trệ.',
};
