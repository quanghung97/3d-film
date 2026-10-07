import 'package:flutter/foundation.dart';

/// Stable widget keys for the whole rectification (Flow E) feature: intro,
/// screening, Q&A, apply sheet, and swap list. One utility for every screen,
/// per `.agents/rules/testing.md` — declared ahead of the screens that
/// consume them (Task 0) so later tasks only attach, never invent, keys.
abstract final class RectificationKey {
  // ---------------------------------------------------------------------
  // E1 — Intro
  // ---------------------------------------------------------------------

  static const introScreen = ValueKey<String>('rectification.introScreen');
  static const introIllustration = ValueKey<String>(
    'rectification.introIllustration',
  );
  static const introParagraph1 = ValueKey<String>(
    'rectification.introParagraph1',
  );
  static const introParagraph2 = ValueKey<String>(
    'rectification.introParagraph2',
  );
  static const introPromoBox = ValueKey<String>('rectification.introPromoBox');
  static const introStartButton = ValueKey<String>(
    'rectification.introStartButton',
  );

  // ---------------------------------------------------------------------
  // E2 — Screening (time range + note)
  // ---------------------------------------------------------------------

  static const screeningScreen = ValueKey<String>(
    'rectification.screeningScreen',
  );
  static const screeningStepLabel = ValueKey<String>(
    'rectification.screeningStepLabel',
  );
  static const screeningTitle = ValueKey<String>(
    'rectification.screeningTitle',
  );
  static const screeningSubtitle = ValueKey<String>(
    'rectification.screeningSubtitle',
  );
  static const screeningRangeTitle = ValueKey<String>(
    'rectification.screeningRangeTitle',
  );

  /// The read-only "From" field that opens the time sheet.
  static const screeningRangeStartField = ValueKey<String>(
    'rectification.screeningRangeStartField',
  );

  /// The read-only "To" field that opens the time sheet.
  static const screeningRangeEndField = ValueKey<String>(
    'rectification.screeningRangeEndField',
  );

  /// The inline message shown when the picked range is empty or over 4 hours.
  static const screeningRangeError = ValueKey<String>(
    'rectification.screeningRangeError',
  );

  /// Save action of the 24-hour time sheet the range fields open.
  static const screeningTimeSheetSaveButton = ValueKey<String>(
    'rectification.screeningTimeSheetSaveButton',
  );
  static const screeningNoteToggle = ValueKey<String>(
    'rectification.screeningNoteToggle',
  );
  static const screeningNoteInput = ValueKey<String>(
    'rectification.screeningNoteInput',
  );
  static const screeningNoteCounter = ValueKey<String>(
    'rectification.screeningNoteCounter',
  );
  static const screeningContinueButton = ValueKey<String>(
    'rectification.screeningContinueButton',
  );

  /// The pencil glyph on the note trigger (Figma `edit-3`, `286:1087`).
  static const screeningNoteIcon = ValueKey<String>(
    'rectification.screeningNoteIcon',
  );

  // ---------------------------------------------------------------------
  // E4/E5/E6 — Q&A with The Priest + terminal result card
  // ---------------------------------------------------------------------

  static const qaScreen = ValueKey<String>('rectification.qaScreen');
  static const qaStepLabel = ValueKey<String>('rectification.qaStepLabel');

  /// The per-row `The Priest` / `You` caption, by its message id (Figma
  /// `2174:25038` / `2174:25275`). The redesign removed the standalone
  /// `center-profile` header, so every row carries its own author label and
  /// a static key would collide across rows.
  static ValueKey<String> qaMessageAuthorLabel(String messageId) =>
      ValueKey<String>('rectification.qaMessageAuthorLabel.$messageId');
  static const qaMessageList = ValueKey<String>('rectification.qaMessageList');
  static const qaComposerField = ValueKey<String>(
    'rectification.qaComposerField',
  );
  static const qaComposerFieldWrapper = ValueKey<String>(
    'rectification.qaComposerFieldWrapper',
  );
  static const qaComposerSendButton = ValueKey<String>(
    'rectification.qaComposerSendButton',
  );

  /// The placeholder assistant bubble shown while a turn is streaming but
  /// has yielded no text yet — the dotted "reading your chart" state.
  static const qaPendingBubble = ValueKey<String>(
    'rectification.qaPendingBubble',
  );

  static const qaResultCard = ValueKey<String>('rectification.qaResultCard');
  static const qaResultCardApplyButton = ValueKey<String>(
    'rectification.qaResultCardApplyButton',
  );
  static const qaResultCardSkipButton = ValueKey<String>(
    'rectification.qaResultCardSkipButton',
  );

  /// One [RectificationMessage] bubble, by its stable message id.
  static ValueKey<String> qaMessageBubble(String messageId) =>
      ValueKey<String>('rectification.qaMessageBubble.$messageId');

  /// The in-bubble divider (Figma `316:1484`) separating two runs inside one
  /// assistant bubble, by that bubble's stable message id. Only rendered
  /// when a message's content actually contains a two-run marker — see
  /// `RectificationQaScreen`.
  static ValueKey<String> qaMessageDivider(String messageId) =>
      ValueKey<String>('rectification.qaMessageDivider.$messageId');

  // ---------------------------------------------------------------------
  // E7 — Apply confirm sheet
  // ---------------------------------------------------------------------

  static const applySheet = ValueKey<String>('rectification.applySheet');
  static const applySheetTimeLabel = ValueKey<String>(
    'rectification.applySheetTimeLabel',
  );

  /// The gradient-filled time value itself (Figma `323:2177`), distinct
  /// from [applySheetTimeLabel]'s static caption above it.
  static const applySheetTimeValue = ValueKey<String>(
    'rectification.applySheetTimeValue',
  );
  static const applySheetWarning = ValueKey<String>(
    'rectification.applySheetWarning',
  );
  static const applySheetConfirmButton = ValueKey<String>(
    'rectification.applySheetConfirmButton',
  );
  static const applySheetBackButton = ValueKey<String>(
    'rectification.applySheetBackButton',
  );

  // ---------------------------------------------------------------------
  // E8 — Swap list (đổi phương án)
  // ---------------------------------------------------------------------

  static const swapScreen = ValueKey<String>('rectification.swapScreen');
  static const swapCountdown = ValueKey<String>('rectification.swapCountdown');
  static const swapApplyNewOptionButton = ValueKey<String>(
    'rectification.swapApplyNewOptionButton',
  );
  static const swapRectifyAgainLink = ValueKey<String>(
    'rectification.swapRectifyAgainLink',
  );

  /// One proposal row in the swap deck, by its stable `ProposedTime.id`.
  static ValueKey<String> swapTimeOption(String proposedTimeId) =>
      ValueKey<String>('rectification.swapTimeOption.$proposedTimeId');
}
