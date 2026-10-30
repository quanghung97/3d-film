# astara_markdown

Astara's local Markdown and LaTeX renderer. It includes incremental
Markdown rendering and streaming reveal support, with local styling hooks for
the app's typography, emphasis, block spacing, code, links, tables, and quotes.

```dart
import 'package:astara_markdown/astara_markdown.dart';

AstaraMarkdown(
  'A **Astara** response with _emphasis_.',
  style: const TextStyle(fontSize: 16),
  animation: AstaraMarkdownAnimation.typewriter,
  isStreaming: true,
)
```

The package is kept local so the app can preserve its current streaming and
error presentation while comparing renderer behavior in Component Audit.
Its BSD-3-Clause license and inherited notices are in [LICENSE](LICENSE).
