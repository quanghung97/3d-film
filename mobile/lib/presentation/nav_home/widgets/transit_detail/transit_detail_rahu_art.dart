import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';

/// Shared immutable inputs; the Home scope retains the decoded asset handle.
class RahuSphereResources {
  RahuSphereResources(this.image, this.program);

  final ui.Image image;
  final ui.FragmentProgram program;
  static Future<ui.FragmentProgram>? _program;

  static Future<RahuSphereResources> load(
    ImageConfiguration configuration,
  ) async {
    final program = _program ??=
        ui.FragmentProgram.fromAsset(
          'shaders/transit_rahu_sphere.frag',
        ).catchError((Object error, StackTrace stack) {
          _program = null;
          Error.throwWithStackTrace(error, stack);
        });
    final stream = Assets.images.transitOrbit.planetRahu.provider().resolve(
      configuration,
    );
    final completer = Completer<ui.Image>();
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        completer.complete(info.image.clone());
        info.dispose();
        stream.removeListener(listener);
      },
      onError: (Object error, StackTrace? stack) {
        completer.completeError(error, stack);
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
    final values = await Future.wait<Object>(
      [completer.future, program],
      cleanUp: (value) {
        if (value is ui.Image) value.dispose();
      },
    );
    return RahuSphereResources(
      values[0] as ui.Image,
      values[1] as ui.FragmentProgram,
    );
  }

  void dispose() => image.dispose();
}

/// Two artwork faces joined by the same texture over a curved sphere.
/// Endpoints remain the unmodified source image and its horizontal mirror.
class TransitDetailRahuArt extends StatefulWidget {
  const TransitDetailRahuArt({
    required this.progress,
    this.resources,
    super.key,
  });

  final double progress;
  final RahuSphereResources? resources;

  @override
  State<TransitDetailRahuArt> createState() => _TransitDetailRahuArtState();
}

class _TransitDetailRahuArtState extends State<TransitDetailRahuArt> {
  ui.FragmentShader? _shader;
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    _retainResources();
  }

  void _retainResources() {
    final resources = widget.resources;
    if (resources == null) return;
    _image = resources.image.clone();
    _shader = resources.program.fragmentShader()
      ..setImageSampler(0, _image!, filterQuality: FilterQuality.medium);
  }

  @override
  void didUpdateWidget(TransitDetailRahuArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resources != widget.resources) {
      _disposeResources();
      _retainResources();
    }
  }

  void _disposeResources() {
    _shader?.dispose();
    _image?.dispose();
    _shader = null;
    _image = null;
  }

  @override
  void dispose() {
    _disposeResources();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.progress.clamp(0.0, 1.0);
    if (progress == 0 || progress == 1) {
      return Transform(
        key: HomeKey.transitOrbitDetailPlanetTransform('rahu'),
        alignment: Alignment.center,
        transform: Matrix4.diagonal3Values(progress == 1 ? -1 : 1, 1, 1),
        child: Assets.images.transitOrbit.planetRahu.image(
          key: HomeKey.transitOrbitDetailPlanet('rahu'),
          fit: BoxFit.contain,
        ),
      );
    }
    assert(
      _shader != null,
      'Prepare Rahu resources before starting its flight.',
    );
    return CustomPaint(
      key: HomeKey.transitRahuSphere,
      painter: _RahuSpherePainter(_shader!, progress),
      size: Size.infinite,
    );
  }
}

class _RahuSpherePainter extends CustomPainter {
  const _RahuSpherePainter(this.shader, this.progress);

  final ui.FragmentShader shader;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, progress);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_RahuSpherePainter oldDelegate) =>
      shader != oldDelegate.shader || progress != oldDelegate.progress;
}
