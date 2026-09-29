# lifelight_markdown

Lifelight's local Markdown and LaTeX renderer. It includes incremental
Markdown rendering and streaming reveal support, with local styling hooks for
the app's typography, emphasis, block spacing, code, links, tables, and quotes.

```dart
import 'package:lifelight_markdown/lifelight_markdown.dart';

LifelightMarkdown(
  'A **Lifelight** response with _emphasis_.',
  style: const TextStyle(fontSize: 16),
  animation: LifelightMarkdownAnimation.typewriter,
  isStreaming: true,
)
```

The package is kept local so the app can preserve its current streaming and
error presentation while comparing renderer behavior in Component Audit.
Its BSD-3-Clause license and inherited notices are in [LICENSE](LICENSE).
