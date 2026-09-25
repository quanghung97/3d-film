import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/app_btn_bg.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/card_select/app_card_select.dart';
import 'package:lifelight/common/widgets/app_card_select_option.dart';
import 'package:lifelight/common/widgets/app_checkbox.dart';
import 'package:lifelight/common/widgets/app_chip.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/app_ornate_modal.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/common/widgets/input/app_input.dart';
import 'package:lifelight/common/widgets/lifemap_cta/app_lifemap_cta.dart';
import 'package:lifelight/domain/astrology/entities/astrology_display.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble_alignment.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown.dart';
import 'package:lifelight/common/widgets/progress/app_segmented_progress.dart';
import 'package:lifelight/common/widgets/app_search_icon.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/component_audit/keys/component_audit_key.dart';
import 'package:lifelight/presentation/nav_journal/journal_pin/widgets/journal_pin_success_content.dart';
import 'package:lifelight/presentation/nav_profile/journal_change_pin/widgets/journal_change_pin_updated_content.dart';
import 'package:lifelight/presentation/nav_profile/widgets/delete_account_content.dart';
import 'package:lifelight/presentation/nav_profile/widgets/logout_confirm_content.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_avatar.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_dasha_timeline_card.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_divider_ornament.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_panel.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_row.dart';

/// A developer-facing catalogue of every shared design-system widget.
///
/// Each entry opens a page rendering that component in **all** of its states at
/// once, so a design/implementation mismatch is visible without hunting for a
/// product screen that happens to use it. Not part of any user journey: it is
/// reached from the floating TEST shortcut in development builds.
///
/// Add a component here in the same change that adds the component itself —
/// an entry missing from this list is a component nobody can eyeball.
class ComponentAuditScreen extends StatefulWidget {
  const ComponentAuditScreen({super.key});

  @override
  State<ComponentAuditScreen> createState() => _ComponentAuditScreenState();
}

class _ComponentAuditScreenState extends State<ComponentAuditScreen> {
  bool _onDarkBackdrop = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final entries = _auditEntries;

    return Scaffold(
      backgroundColor: colors.surface.background,
      appBar: AppBar(
        title: const Text('Component audit'),
        actions: [
          IconButton(
            key: ComponentAuditKey.backdropToggle,
            tooltip: _onDarkBackdrop
                ? 'Switch to light backdrop'
                : 'Switch to dark backdrop',
            icon: Icon(_onDarkBackdrop ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => setState(() => _onDarkBackdrop = !_onDarkBackdrop),
          ),
        ],
      ),
      body: ListView.separated(
        key: ComponentAuditKey.list,
        padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
        itemCount: entries.length,
        separatorBuilder: (_, _) =>
            Divider(height: 1, color: colors.border.subtle),
        itemBuilder: (context, index) {
          final entry = entries[index];
          return ListTile(
            key: ComponentAuditKey.entry(entry.id),
            title: Text(
              entry.name,
              style: AppTypography.of(context).body.emphasis,
            ),
            subtitle: Text(
              entry.summary,
              style: AppTypography.of(context).body.secondary,
            ),
            trailing: Icon(Icons.chevron_right, color: colors.text.secondary),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => _ComponentAuditDetailPage(
                  entry: entry,
                  onDarkBackdrop: _onDarkBackdrop,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Detail page: one component, every state, stacked vertically.
class _ComponentAuditDetailPage extends StatelessWidget {
  const _ComponentAuditDetailPage({
    required this.entry,
    required this.onDarkBackdrop,
  });

  final _AuditEntry entry;
  final bool onDarkBackdrop;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: onDarkBackdrop
          ? colors.surface.overlay
          : colors.surface.background,
      appBar: AppBar(title: Text(entry.name)),
      body: ListView(
        key: ComponentAuditKey.detailBody,
        padding: EdgeInsets.all(AppSpacing.lg),
        children: [
          for (final state in entry.states) ...[
            _StateGroup(
              label: state.label,
              note: state.note,
              child: state.build(context),
            ),
            SizedBox(height: AppSpacing.xl),
          ],
        ],
      ),
    );
  }
}

/// A labelled swatch around one rendered state.
class _StateGroup extends StatelessWidget {
  const _StateGroup({required this.label, required this.child, this.note});

  final String label;
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          key: ComponentAuditKey.stateGroup(label),
          style: AppTypography.of(context).label.small.semibold,
        ),
        if (note != null) ...[
          SizedBox(height: 2.h),
          Text(note!, style: AppTypography.of(context).label.small),
        ],
        SizedBox(height: AppSpacing.sm),
        DecoratedBox(
          key: ComponentAuditKey.statePreview(label),
          decoration: BoxDecoration(
            color: colors.surface.frame,
            border: Border.all(color: colors.border.subtle),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Padding(padding: EdgeInsets.all(AppSpacing.md), child: child),
        ),
      ],
    );
  }
}

/// One component in the catalogue.
class _AuditEntry {
  const _AuditEntry({
    required this.id,
    required this.name,
    required this.summary,
    required this.states,
  });

  /// Stable id used for this entry's widget key — never the list position.
  final String id;
  final String name;
  final String summary;
  final List<_AuditState> states;
}

/// One rendered state within a component's detail page.
class _AuditState {
  const _AuditState({required this.label, required this.build, this.note});

  final String label;
  final String? note;
  final WidgetBuilder build;
}

/// The catalogue itself. Every shared widget under `lib/common/widgets/`
/// should appear here.
final List<_AuditEntry> _auditEntries = [
  _AuditEntry(
    id: 'appButton',
    name: 'AppButton',
    summary: '5 variants x 3 sizes, enabled and disabled',
    states: [
      for (final variant in AppButtonVariant.values)
        _AuditState(
          label: 'Variant: ${variant.name}',
          note: 'Sizes s / m / l, then disabled',
          build: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final size in AppButtonSize.values) ...[
                AppButton(
                  label: 'Back to home (${size.name})',
                  variant: variant,
                  size: size,
                  onPressed: () {},
                ),
                SizedBox(height: AppSpacing.sm),
              ],
              AppButton(
                label: 'Disabled',
                variant: variant,
                enabled: false,
                onPressed: () {},
              ),
            ],
          ),
        ),
    ],
  ),
  _AuditEntry(
    id: 'appCheckbox',
    name: 'AppCheckbox',
    summary: 'On and off, both with the brand gradient border',
    states: [
      _AuditState(label: 'Off / On', build: (context) => const _CheckboxDemo()),
    ],
  ),
  _AuditEntry(
    id: 'appChip',
    name: 'AppChip',
    summary: 'Default and selected',
    states: [
      _AuditState(
        label: 'Default / Selected',
        build: (context) => Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: const [
            AppChip(label: 'Female', selected: false),
            AppChip(label: 'Male', selected: true),
          ],
        ),
      ),
    ],
  ),
  _AuditEntry(
    id: 'appInput',
    name: 'AppInput',
    summary: '4 field types: empty, filled, focused, disabled',
    states: [
      for (final type in AppInputType.values)
        for (final state in ['Empty', 'Filled', 'Disabled'])
          _AuditState(
            label: '${type.name}: $state',
            build: (context) => AppInput(
              type: type,
              placeholder: _inputPlaceholder(type),
              initialValue: state == 'Filled' ? _inputPlaceholder(type) : null,
              enabled: state != 'Disabled',
              maxLength: type == AppInputType.textarea ? 250 : null,
            ),
          ),
      for (final type in AppInputType.values)
        _AuditState(
          label: '${type.name}: Focused',
          note: 'Tap the field to inspect its focused style',
          build: (context) => AppInput(
            type: type,
            placeholder: _inputPlaceholder(type),
            maxLength: type == AppInputType.textarea ? 250 : null,
          ),
        ),
    ],
  ),
  _AuditEntry(
    id: 'appCardSelect',
    name: 'AppCardSelect',
    summary: 'Selected/resting, with and without the PRO badge',
    states: [
      _AuditState(
        label: 'Selected, gated',
        build: (context) => const AppCardSelect(
          title: 'Balanced',
          description: 'Deeper context',
          selected: true,
          pro: true,
        ),
      ),
      _AuditState(
        label: 'Resting, gated',
        build: (context) => const AppCardSelect(
          title: 'Balanced',
          description: 'Deeper context',
          selected: false,
          pro: true,
        ),
      ),
      _AuditState(
        label: 'Resting, ungated',
        build: (context) => const AppCardSelect(
          title: 'Balanced',
          description: 'Deeper context',
          selected: false,
        ),
      ),
      _AuditState(
        label: 'Selected, ungated',
        build: (context) => const AppCardSelect(
          title: 'Balanced',
          description: 'Deeper context',
          selected: true,
        ),
      ),
    ],
  ),
  _AuditEntry(
    id: 'appCardSelectOption',
    name: 'AppCardSelectOption',
    summary: 'Radio-style option, with and without trailing icon',
    states: [
      _AuditState(
        label: 'Selected / default',
        note: 'Tap either row to move the selection',
        build: (context) => const _CardSelectOptionDemo(),
      ),
      _AuditState(
        label: 'Without trailing icon',
        build: (context) =>
            const AppCardSelectOption(label: 'Know exactly', selected: false),
      ),
    ],
  ),
  _AuditEntry(
    id: 'appLifemapCta',
    name: 'AppLifemapCta',
    summary: 'Vedic/western, enabled/disabled, with optional subtitle',
    states: [
      _AuditState(
        label: 'Vedic',
        build: (context) => const AppLifemapCta(title: 'Life map'),
      ),
      _AuditState(
        label: 'Western',
        note: 'Its illustration deliberately bleeds past the card edge',
        build: (context) =>
            const AppLifemapCta(title: 'Life map', mode: AstrologyMode.western),
      ),
      _AuditState(
        label: 'Western, with subtitle (rectification)',
        build: (context) => const AppLifemapCta(
          title: 'Rectification',
          subtitle: 'Cập nhật giờ sinh',
          mode: AstrologyMode.western,
        ),
      ),
      for (final mode in AstrologyMode.values)
        _AuditState(
          label: '${mode.name}: Enabled',
          build: (context) =>
              AppLifemapCta(title: 'Life map', mode: mode, onTap: () {}),
        ),
    ],
  ),
  _AuditEntry(
    id: 'appBottomNav',
    name: 'AppBottomNav',
    summary: '5 tabs; idle, busy, and disabled',
    states: [
      _AuditState(
        label: 'Each tab selected in turn',
        note: 'Tap a tab to move the selection',
        build: (context) => const _BottomNavDemo(),
      ),
      _AuditState(
        label: 'Busy: ask',
        build: (context) => const AppBottomNav(selectedIndex: 0, busyIndex: 1),
      ),
      _AuditState(
        label: 'No tap handler',
        build: (context) => const AppBottomNav(selectedIndex: 0),
      ),
    ],
  ),
  _AuditEntry(
    id: 'appSearchIcon',
    name: 'AppSearchIcon',
    summary: 'Stroke icon tinted with icon.secondary',
    states: [
      _AuditState(
        label: 'Default (16dp) and enlarged',
        note: 'Enlarged only to make the stroke weight legible',
        build: (context) => Row(
          children: [
            const AppSearchIcon(),
            SizedBox(width: AppSpacing.lg),
            const AppSearchIcon(size: 32),
          ],
        ),
      ),
    ],
  ),
  _AuditEntry(
    id: 'appBtnBg',
    name: 'AppBtnBg',
    summary: 'Decorative double-ring frame',
    states: [
      _AuditState(
        label: 'Figma height (76), stretched to the available width',
        note:
            'Figma draws it 358 wide; the gallery gutter is narrower, and '
            'the frame is designed to stretch, so width is left to the parent',
        build: (context) => const SizedBox(height: 76, child: AppBtnBg()),
      ),
    ],
  ),
  _AuditEntry(
    id: 'appCardBg',
    name: 'AppCardBg',
    summary: 'Card frame, active and deactive',
    states: [
      _AuditState(
        label: 'Active',
        build: (context) =>
            const SizedBox(height: 80, child: AppCardBg(isActive: true)),
      ),
      _AuditState(
        label: 'Deactive',
        build: (context) =>
            const SizedBox(height: 80, child: AppCardBg(isActive: false)),
      ),
    ],
  ),
  _AuditEntry(
    id: 'appDialogBg',
    name: 'AppDialogBg',
    summary: 'Notched dialog frame, normal and lighter',
    states: [
      _AuditState(
        label: 'Lighter',
        build: (context) =>
            const SizedBox(height: 110, child: AppDialogBg(isLighter: true)),
      ),
      _AuditState(
        label: 'Normal',
        build: (context) => const SizedBox(height: 110, child: AppDialogBg()),
      ),
      _AuditState(
        label: 'Dark flag',
        note: 'Currently renders the same asset as Normal',
        build: (context) => const SizedBox(height: 110, child: AppDialogBg()),
      ),
    ],
  ),
  _AuditEntry(
    id: 'ornamentalDialogs',
    name: 'Ornamental dialogs',
    summary: 'Profile and Journal dialogs with the ornamental background',
    states: [
      _AuditState(
        label: 'Profile: Log out',
        build: (context) => _OrnamentalDialogDemo(
          content: (dialogContext) => LogoutConfirmContent(
            onLogoutConfirmed: () => Navigator.of(dialogContext).pop(),
          ),
        ),
      ),
      _AuditState(
        label: 'Profile: Delete account',
        build: (context) => _OrnamentalDialogDemo(
          content: (dialogContext) => DeleteAccountContent(
            onDeleteConfirmed: () => Navigator.of(dialogContext).pop(),
          ),
        ),
      ),
      _AuditState(
        label: 'Journal: PIN created',
        build: (context) => _OrnamentalDialogDemo(
          content: (dialogContext) => JournalPinSuccessContent(
            onViewJournal: () => Navigator.of(dialogContext).pop(),
          ),
        ),
      ),
      _AuditState(
        label: 'Journal: PIN reset',
        build: (context) => _OrnamentalDialogDemo(
          content: (dialogContext) => JournalPinSuccessContent(
            isReset: true,
            onViewJournal: () => Navigator.of(dialogContext).pop(),
          ),
        ),
      ),
      _AuditState(
        label: 'Journal: PIN reset from settings',
        build: (context) => _OrnamentalDialogDemo(
          content: (dialogContext) => JournalPinSuccessContent(
            isReset: true,
            fromSettings: true,
            onViewJournal: () => Navigator.of(dialogContext).pop(),
          ),
        ),
      ),
      _AuditState(
        label: 'Profile: PIN updated',
        build: (context) => _OrnamentalDialogDemo(
          content: (dialogContext) => JournalChangePinUpdatedContent(
            onDone: () => Navigator.of(dialogContext).pop(),
          ),
        ),
      ),
      _AuditState(
        label: 'Journal: Discard draft',
        build: (context) => _OrnamentalDialogDemo(
          content: (dialogContext) {
            final l10n = AppLocalizations.of(dialogContext)!;
            return AppOrnateModal(
              title: l10n.journalCancelTitle,
              description: l10n.journalCancelDescription,
              actions: [
                AppOrnateModalAction(
                  label: l10n.journalCancelDiscardCta,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
                AppOrnateModalAction(
                  label: l10n.journalCancelKeepWritingCta,
                  variant: AppButtonVariant.link,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
              ],
            );
          },
        ),
      ),
      _AuditState(
        label: 'Journal: Save changes',
        build: (context) => _OrnamentalDialogDemo(
          content: (dialogContext) {
            final l10n = AppLocalizations.of(dialogContext)!;
            return AppOrnateModal(
              title: l10n.journalSaveConfirmTitle,
              description: l10n.journalSaveConfirmDescription,
              actions: [
                AppOrnateModalAction(
                  label: l10n.journalSaveConfirmSaveCta,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
                AppOrnateModalAction(
                  label: l10n.journalSaveConfirmDiscardCta,
                  variant: AppButtonVariant.link,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
              ],
            );
          },
        ),
      ),
      _AuditState(
        label: 'Journal: Delete entry',
        build: (context) => _OrnamentalDialogDemo(
          content: (dialogContext) {
            final l10n = AppLocalizations.of(dialogContext)!;
            return AppOrnateModal(
              title: l10n.journalDeleteConfirmTitle,
              description: l10n.journalDeleteConfirmDescription,
              axis: Axis.horizontal,
              actions: [
                AppOrnateModalAction(
                  label: l10n.journalDeleteConfirmCancelCta,
                  variant: AppButtonVariant.link,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
                AppOrnateModalAction(
                  label: l10n.journalDeleteConfirmCta,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
              ],
            );
          },
        ),
      ),
    ],
  ),
  _AuditEntry(
    id: 'appSegmentedProgress',
    name: 'AppSegmentedProgress',
    summary: 'Gradient segments; none, partial and all active',
    states: [
      _AuditState(
        label: 'Step 0 of 3 (none active)',
        build: (context) => const AppSegmentedProgress(total: 3, current: 0),
      ),
      _AuditState(
        label: 'Step 1 of 3',
        build: (context) => const AppSegmentedProgress(total: 3, current: 1),
      ),
      _AuditState(
        label: 'Step 2 of 3',
        build: (context) => const AppSegmentedProgress(total: 3, current: 2),
      ),
      _AuditState(
        label: 'Step 3 of 3 (all active)',
        build: (context) => const AppSegmentedProgress(total: 3, current: 3),
      ),
    ],
  ),
  _AuditEntry(
    id: 'appMessageBubble',
    name: 'AppMessageBubble',
    summary: 'Assistant/user, light/dark, with and without a timestamp',
    states: [
      for (final mode in MesageBubbleMode.values)
        for (final alignment in AppMessageBubbleAlignment.values)
          for (final hasTimestamp in [true, false])
            _AuditState(
              label:
                  '${alignment.name == 'assistant' ? 'Assistant' : 'User'}, '
                  '${mode.name}, ${hasTimestamp ? 'with timestamp' : 'no timestamp'}',
              build: (context) => AppMessageBubble(
                alignment: alignment,
                bubbleMode: mode,
                timestamp: hasTimestamp ? '14:23' : null,
                child: Text(
                  alignment == AppMessageBubbleAlignment.assistant
                      ? 'Chào bạn! Chúng ta sẽ cùng xác định cung Mọc.'
                      : 'Nhóm D',
                ),
              ),
            ),
    ],
  ),
  _AuditEntry(
    id: 'appStreamingMarkdown',
    name: 'AppStreamingMarkdown',
    summary: 'Waiting, inline animated dots, and finished Markdown',
    states: [
      _AuditState(
        label: 'Waiting for the first chunk',
        build: (context) => AppStreamingMarkdown(
          text: '',
          isStreaming: true,
          waitingLabel: 'Looking to your chart for insight and guidance',
          indicatorColor: context.appColors.text.onPrimary,
        ),
      ),
      _AuditState(
        label: 'Streaming: short line',
        build: (context) => AppStreamingMarkdown(
          text: 'The stars are aligning.',
          isStreaming: true,
          indicatorColor: context.appColors.text.onPrimary,
        ),
      ),
      _AuditState(
        label: 'Streaming: wrapped and formatted',
        build: (context) => AppStreamingMarkdown(
          text:
              'Your **Life Map** reveals a grounded direction for today. '
              'Take a moment to notice what matters most right now.',
          isStreaming: true,
          indicatorColor: context.appColors.text.onPrimary,
        ),
      ),
      _AuditState(
        label: 'Finished',
        build: (context) => const AppStreamingMarkdown(
          text: 'Your **Life Map** is ready.',
          revealText: false,
        ),
      ),
    ],
  ),
  _AuditEntry(
    id: 'appToast',
    name: 'AppToast',
    summary: '4 types, with and without a title; drag up to dismiss',
    states: [
      for (final type in AppToastType.values)
        _AuditState(
          label: 'Type: ${type.name}',
          note: 'Figma copy for this variant',
          build: (context) => AppToast(
            title: _toastTitle(type),
            message: _toastMessage(type),
            type: type,
          ),
        ),
      _AuditState(
        label: 'Message only',
        note: 'Title omitted — the heading row collapses',
        build: (context) => const AppToast(message: 'Đã lưu thay đổi của bạn.'),
      ),
      _AuditState(
        label: 'Overlay, drag up to dismiss',
        note: 'Shows the real overlay toast, which auto-dismisses after 3s',
        build: (context) => const _ToastOverlayDemo(),
      ),
    ],
  ),
  _AuditEntry(
    id: 'synastryAvatar',
    name: 'SynastryAvatar',
    summary:
        'Gold-ring disc for all twelve zodiac glyphs, plus the empty state',
    states: [
      _AuditState(
        label: 'All twelve signs + empty',
        note:
            'ZodiacSign.unknown is not shown as its own disc: SynastryAvatar '
            'renders it identically to a null sign (no glyph), so it is '
            'folded into the empty state below',
        build: (context) {
          final l10n = AppLocalizations.of(context)!;
          return Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (final sign in ZodiacSign.values)
                if (sign != ZodiacSign.unknown)
                  _ZodiacAvatarSample(
                    sign: sign,
                    label: sign.displayName(l10n),
                  ),
              const _ZodiacAvatarSample(
                sign: null,
                label: 'Empty (no sign / unknown)',
              ),
            ],
          );
        },
      ),
    ],
  ),
  _AuditEntry(
    id: 'synastryReadingKootaRow',
    name: 'SynastryReadingKootaRow',
    summary: 'One Ashta Koota factor: name, score/maxScore, and a 4pt bar',
    states: [
      _AuditState(
        label: 'Partial score',
        note:
            'Sits on the Koota panel\'s parchment surface — use the light '
            'backdrop (default) to check it accurately',
        build: (context) => const SynastryReadingKootaRow(
          score: SynastryKootaScore(
            factor: 'Graha Maitri',
            score: 3,
            maxScore: 5,
            detail: 'Friendly planetary lords',
          ),
        ),
      ),
      _AuditState(
        label: 'Full score',
        note:
            'score == maxScore switches the name and bar to the gold '
            'gradient treatment',
        build: (context) => const SynastryReadingKootaRow(
          score: SynastryKootaScore(
            factor: 'Nadi',
            score: 8,
            maxScore: 8,
            detail: 'Full Nadi match',
          ),
        ),
      ),
      _AuditState(
        label: 'Zero score',
        build: (context) => const SynastryReadingKootaRow(
          score: SynastryKootaScore(
            factor: 'Bhakoot',
            score: 0,
            maxScore: 7,
            detail: 'Conflicting moon-sign axis',
          ),
        ),
      ),
      _AuditState(
        label: 'Fractional score',
        note: 'score/maxScore are num — real backend data can be fractional',
        build: (context) => const SynastryReadingKootaRow(
          score: SynastryKootaScore(
            factor: 'Vashya',
            score: 0.5,
            maxScore: 2,
            detail: 'Partial mutual control',
          ),
        ),
      ),
      _AuditState(
        label: 'maxScore == 0 guard',
        note:
            'Guards against dividing by zero; renders an empty bar '
            'instead of throwing',
        build: (context) => const SynastryReadingKootaRow(
          score: SynastryKootaScore(
            factor: 'Varna',
            score: 0,
            maxScore: 0,
            detail: 'Varna score unavailable',
          ),
        ),
      ),
    ],
  ),
  _AuditEntry(
    id: 'synastryReadingKootaPanel',
    name: 'SynastryReadingKootaPanel',
    summary: 'Parchment card holding every Ashta Koota factor row',
    states: [
      _AuditState(
        label: 'All eight factors',
        note:
            'Renders on its own AppDialogBg parchment — the light '
            'backdrop (default) is the meaningful one',
        build: (context) => const SynastryReadingKootaPanel(
          scores: [
            SynastryKootaScore(
              factor: 'Varna',
              score: 1,
              maxScore: 1,
              detail: 'Compatible varna placement',
            ),
            SynastryKootaScore(
              factor: 'Vashya',
              score: 1,
              maxScore: 2,
              detail: 'Partial mutual control',
            ),
            SynastryKootaScore(
              factor: 'Tara',
              score: 2,
              maxScore: 3,
              detail: 'Favourable birth-star pairing',
            ),
            SynastryKootaScore(
              factor: 'Yoni',
              score: 4,
              maxScore: 4,
              detail: 'Perfect Yoni match',
            ),
            SynastryKootaScore(
              factor: 'Graha Maitri',
              score: 3,
              maxScore: 5,
              detail: 'Friendly planetary lords',
            ),
            SynastryKootaScore(
              factor: 'Gana',
              score: 4,
              maxScore: 6,
              detail: 'Compatible temperament',
            ),
            SynastryKootaScore(
              factor: 'Bhakoot',
              score: 0,
              maxScore: 7,
              detail: 'Conflicting moon-sign axis',
            ),
            SynastryKootaScore(
              factor: 'Nadi',
              score: 8,
              maxScore: 8,
              detail: 'Full Nadi match',
            ),
          ],
        ),
      ),
    ],
  ),
  _AuditEntry(
    id: 'synastryReadingDividerOrnament',
    name: 'SynastryReadingDividerOrnament',
    summary: 'Decorative centered rule between reading sections',
    states: [
      _AuditState(
        label: 'Default',
        note:
            'Designed for the dark tab ground — switch to the dark '
            'backdrop to check it accurately',
        build: (context) => const SynastryReadingDividerOrnament(),
      ),
    ],
  ),
  _AuditEntry(
    id: 'synastryDashaTimelineCard',
    name: 'SynastryDashaTimelineCard',
    summary: '"Lunar Mansions Path" dasha timeline chart',
    states: [
      _AuditState(
        label: 'Points across all three tags',
        note:
            'Renders on its own AppDialogBg parchment — the light '
            'backdrop (default) is the meaningful one',
        build: (context) =>
            SynastryDashaTimelineCard(timeline: _dashaTimelineSample()),
      ),
      _AuditState(
        label: 'Empty timeline',
        note:
            'No points still renders the lanes, axis and legend shell '
            'without markers or a "now" indicator',
        build: (context) => const SynastryDashaTimelineCard(
          timeline: SynastryDashaTimeline(
            windowPreset: SynastryWindowPreset.threeYears,
            granularity: SynastryDashaGranularity.year,
            anchorDate: '2027-06-01',
            from: '2025-01-01',
            to: '2029-01-01',
            points: [],
          ),
        ),
      ),
    ],
  ),
];

/// A realistic three-point "Lunar Mansions Path" sample spanning all three
/// [SynastryDashaTag] lanes, for the `synastryDashaTimelineCard` audit entry.
SynastryDashaTimeline _dashaTimelineSample() => SynastryDashaTimeline(
  windowPreset: SynastryWindowPreset.threeYears,
  granularity: SynastryDashaGranularity.year,
  anchorDate: '2027-06-01',
  from: '2025-01-01',
  to: '2029-01-01',
  points: [
    _dashaPointSample(
      date: '2026-03-01',
      tag: SynastryDashaTag.supportive,
      mahaLordA: 'Jupiter',
      antarLordA: 'Venus',
      pratyantarLordA: 'Mercury',
      mahaLordB: 'Venus',
      antarLordB: 'Moon',
      pratyantarLordB: 'Jupiter',
      score: 8,
    ),
    _dashaPointSample(
      date: '2027-06-01',
      tag: SynastryDashaTag.neutral,
      mahaLordA: 'Saturn',
      antarLordA: 'Mercury',
      pratyantarLordA: 'Rahu',
      mahaLordB: 'Mercury',
      antarLordB: 'Saturn',
      pratyantarLordB: 'Sun',
      score: 5,
    ),
    _dashaPointSample(
      date: '2028-09-01',
      tag: SynastryDashaTag.caution,
      mahaLordA: 'Rahu',
      antarLordA: 'Mars',
      pratyantarLordA: 'Ketu',
      mahaLordB: 'Mars',
      antarLordB: 'Rahu',
      pratyantarLordB: 'Saturn',
      score: 2,
    ),
  ],
);

SynastryDashaPoint _dashaPointSample({
  required String date,
  required SynastryDashaTag tag,
  required String mahaLordA,
  required String antarLordA,
  required String pratyantarLordA,
  required String mahaLordB,
  required String antarLordB,
  required String pratyantarLordB,
  required num score,
}) => SynastryDashaPoint(
  startDate: date,
  endDate: date,
  representativeDate: date,
  mahaLordA: mahaLordA,
  antarLordA: antarLordA,
  pratyantarLordA: pratyantarLordA,
  mahaLordB: mahaLordB,
  antarLordB: antarLordB,
  pratyantarLordB: pratyantarLordB,
  tag: tag,
  score: score,
  signals: const SynastryDashaSignals(
    relationship: 'friend',
    strength: 'moderate',
    varga: 'D9',
  ),
);

class _OrnamentalDialogDemo extends StatelessWidget {
  const _OrnamentalDialogDemo({required this.content});

  final DialogContentBuilder content;

  @override
  Widget build(BuildContext context) => AppButton(
    label: 'Open dialog',
    onPressed: () => AppDialogWrapper.showOrnamentalDialog<void>(
      context: context,
      content: content,
    ),
  );
}

/// Figma's own sample heading per variant, so the gallery shows the component
/// with the copy it was designed against.
String _toastTitle(AppToastType type) => switch (type) {
  AppToastType.success => 'Vận Trình Khởi Sắc',
  AppToastType.error => 'Nghịch Hành Cản Trở',
  AppToastType.warning => 'Góc Chiếu Xung Khắc',
  AppToastType.info => 'Kỳ Trăng Tròn Tiếp Theo',
};

String _toastMessage(AppToastType type) => switch (type) {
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

/// The drag-to-dismiss behaviour only exists on the overlay entry, so the
/// gallery needs a trigger rather than an inline card to exercise it.
class _ToastOverlayDemo extends StatelessWidget {
  const _ToastOverlayDemo();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final type in AppToastType.values) ...[
        AppButton(
          key: ComponentAuditKey.toastTrigger(type.name),
          label: 'Show ${type.name}',
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.s,
          onPressed: () => AppToast.show(
            title: _toastTitle(type),
            message: _toastMessage(type),
            type: type,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
      ],
    ],
  );
}

/// Figma's own sample copy per field type, so the gallery shows each field
/// with text that reflects what it is actually for.
String _inputPlaceholder(AppInputType type) => switch (type) {
  AppInputType.text => 'Nhap noi dung',
  AppInputType.calendar => '28 / 09 / 1996',
  AppInputType.time => '08 : 45 AM',
  AppInputType.textarea =>
    'E.x: My mom said I was born around lunchtime, approximately 11am to 1pm.',
};

/// Option rows need local state so the selection can actually be moved.
class _CardSelectOptionDemo extends StatefulWidget {
  const _CardSelectOptionDemo();

  @override
  State<_CardSelectOptionDemo> createState() => _CardSelectOptionDemoState();
}

class _CardSelectOptionDemoState extends State<_CardSelectOptionDemo> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    const labels = ['Know exactly', 'Only know approximate time'];
    return Column(
      children: [
        for (var index = 0; index < labels.length; index++) ...[
          if (index > 0) SizedBox(height: AppSpacing.sm),
          AppCardSelectOption(
            label: labels[index],
            selected: index == _selected,
            showTrailingIcon: true,
            onTap: () => setState(() => _selected = index),
          ),
        ],
      ],
    );
  }
}

/// The nav bar is stateless, so the gallery owns the selected index.
class _BottomNavDemo extends StatefulWidget {
  const _BottomNavDemo();

  @override
  State<_BottomNavDemo> createState() => _BottomNavDemoState();
}

class _BottomNavDemoState extends State<_BottomNavDemo> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) => AppBottomNav(
    selectedIndex: _selected,
    onTap: (index) => setState(() => _selected = index),
  );
}

/// One labelled disc in the SynastryAvatar gallery.
class _ZodiacAvatarSample extends StatelessWidget {
  const _ZodiacAvatarSample({required this.sign, required this.label});

  final ZodiacSign? sign;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SynastryAvatar(width: 72, sign: sign),
      SizedBox(height: AppSpacing.xs),
      Text(label, style: AppTypography.of(context).label.small),
    ],
  );
}

/// Checkbox needs local state to be tappable in the gallery.
class _CheckboxDemo extends StatefulWidget {
  const _CheckboxDemo();

  @override
  State<_CheckboxDemo> createState() => _CheckboxDemoState();
}

class _CheckboxDemoState extends State<_CheckboxDemo> {
  bool _first = false;
  bool _second = true;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AppCheckbox(
        value: _first,
        onChanged: (value) => setState(() => _first = value),
      ),
      SizedBox(width: AppSpacing.lg),
      AppCheckbox(
        value: _second,
        onChanged: (value) => setState(() => _second = value),
      ),
      SizedBox(width: AppSpacing.lg),
      Text('Tap to toggle', style: AppTypography.of(context).label.small),
    ],
  );
}
