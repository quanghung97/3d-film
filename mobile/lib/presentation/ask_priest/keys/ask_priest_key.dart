import 'package:flutter/foundation.dart';

/// Stable widget keys for the Ask The Priest feature.
abstract final class AskPriestKey {
  static const screen = ValueKey<String>('presentation.askPriest.screen');
  static const questionField = ValueKey<String>(
    'presentation.askPriest.questionField',
  );
  static const questionPlaceholder = ValueKey<String>(
    'presentation.askPriest.questionPlaceholder',
  );
  static const characterCounter = ValueKey<String>(
    'presentation.askPriest.characterCounter',
  );
  static const sendButton = ValueKey<String>(
    'presentation.askPriest.sendButton',
  );
  static const sendIcon = ValueKey<String>('presentation.askPriest.sendIcon');
  static const cancelButton = ValueKey<String>(
    'presentation.askPriest.cancelButton',
  );
  static const replyNote = ValueKey<String>('presentation.askPriest.replyNote');
  static const processingOverlay = ValueKey<String>(
    'presentation.askPriest.processingOverlay',
  );
  static const processingLetterArtwork = ValueKey<String>(
    'presentation.askPriest.processingLetterArtwork',
  );
  static const processingTitle = ValueKey<String>(
    'presentation.askPriest.processingTitle',
  );
  static const processingDescription = ValueKey<String>(
    'presentation.askPriest.processingDescription',
  );
  static const errorMessage = ValueKey<String>(
    'presentation.askPriest.errorMessage',
  );
  static const backToListButton = ValueKey<String>(
    'presentation.askPriest.backToListButton',
  );
}
