import 'dart:async';

Future<void> stopRenderingBeforeTextureTeardown({
  required Future<void> Function() stopRendering,
  required Future<void> Function() destroyTexture,
}) async {
  await stopRendering();
  await destroyTexture();
}
