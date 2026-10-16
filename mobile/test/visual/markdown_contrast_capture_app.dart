import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_markdown_key.dart';
import 'package:lifelight/common/widgets/markdown/app_markdown.dart';
import 'package:lifelight/core/theme/app_theme.dart';

/// Controlled native capture entry point; does not mount feature state/services.
void main() => runApp(
  ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      theme: AppTheme.western,
      home: const _MarkdownContrastCapture(),
    ),
  ),
);

class _MarkdownContrastCapture extends StatefulWidget {
  const _MarkdownContrastCapture();

  @override
  State<_MarkdownContrastCapture> createState() =>
      _MarkdownContrastCaptureState();
}

class _MarkdownContrastCaptureState extends State<_MarkdownContrastCapture> {
  bool _dark = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _dark ? const Color(0xFF111118) : const Color(0xFFEBDECC),
    appBar: AppBar(
      title: const Text('Markdown contrast fixture'),
      actions: [
        TextButton(
          key: AppMarkdownKey.surfaceToggle,
          onPressed: () => setState(() => _dark = !_dark),
          child: Text(_dark ? 'Show parchment' : 'Show dark'),
        ),
      ],
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: AppMarkdown(
          '# Readable Markdown\n\n'
          'Prose **bold** *italic* and [a link](https://example.com).\n\n'
          '> A readable quote with `inline code`.\n\n'
          '- List marker\n\n[x] Checked task\n\n( ) Radio option\n\n'
          '| Header | Detail |\n| --- | --- |\n| Body | **Strong** |\n\n'
          '```dart\n// Syntax stays readable\nfinal answer = "Hello";\n```\n\n'
          r'Native math \(x+2\) and citation [1].',
          rendererKey: AppMarkdownKey.body,
          surface: _dark ? AppMarkdownSurface.dark : AppMarkdownSurface.light,
          isStreaming: false,
        ),
      ),
    ),
  );
}
