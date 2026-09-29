import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_parchment_sheet.dart';
import 'package:lifelight/common/widgets/input/app_input.dart';
import 'package:lifelight/common/widgets/lifemap_cta/app_lifemap_cta.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/transit_feed.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';
import 'package:lifelight/domain/synastry/entities/enums/koota_factor_enum.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble_alignment.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/common/widgets/progress/app_segmented_progress.dart';
import 'package:lifelight/common/widgets/app_search_icon.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart'
    show
        BlockQuoteStyle,
        HeadingStyle,
        LifelightMarkdownStyleSheet,
        LinkStyle,
        ListStyle,
        TableStyle;
import 'package:lifelight/presentation/nav_conversation/conversation_detail/widgets/conversation_assistant_message_row.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/widgets/conversation_user_message_row.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_bloc/home_transit_bloc.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_overview.dart';
import 'package:lifelight/presentation/notification/widgets/notification_card.dart';
import 'package:lifelight/presentation/notification/widgets/notification_detail_sheet.dart';
import 'package:lifelight/presentation/component_audit/cubit/component_audit_cubit.dart';
import 'package:lifelight/presentation/component_audit/keys/component_audit_key.dart';
import 'package:lifelight/presentation/nav_journal/journal_pin/widgets/journal_pin_success_content.dart';
import 'package:lifelight/presentation/nav_profile/journal_change_pin/widgets/journal_change_pin_updated_content.dart';
import 'package:lifelight/presentation/nav_profile/widgets/delete_account_content.dart';
import 'package:lifelight/presentation/nav_profile/widgets/logout_confirm_content.dart';
import 'package:lifelight/presentation/synastry/reading/widgets/synastry_reading_narrative.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_avatar.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_dasha_timeline_card.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_divider_ornament.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_header.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_card.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_panel.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_row.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_overview_card.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_tight_conjunctions_card.dart';

/// A developer-facing catalogue of every shared design-system widget.
///
/// Each entry opens a page rendering that component in **all** of its states at
/// once, so a design/implementation mismatch is visible without hunting for a
/// product screen that happens to use it. Not part of any user journey: it is
/// reached from the floating TEST shortcut in development builds.
///
/// Add a component here in the same change that adds the component itself —
/// an entry missing from this list is a component nobody can eyeball.
class ComponentAuditScreen extends StatelessWidget {
  const ComponentAuditScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider<ComponentAuditBackdropCubit>(
        create: (_) => ComponentAuditBackdropCubit(),
        child: const _ComponentAuditView(),
      );
}

class _ComponentAuditView extends StatelessWidget {
  const _ComponentAuditView();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final entries = _auditEntries;
    final onDarkBackdrop = context.watch<ComponentAuditBackdropCubit>().state;

    return Scaffold(
      backgroundColor: colors.surface.background,
      appBar: AppBar(
        title: const Text('Component audit'),
        actions: [
          IconButton(
            key: ComponentAuditKey.backdropToggle,
            tooltip: onDarkBackdrop
                ? 'Switch to light backdrop'
                : 'Switch to dark backdrop',
            icon: Icon(onDarkBackdrop ? Icons.light_mode : Icons.dark_mode),
            onPressed: context.read<ComponentAuditBackdropCubit>().toggle,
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
                  onDarkBackdrop: onDarkBackdrop,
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

class _AuditTransitRepository implements ITransitRepository {
  const _AuditTransitRepository(this.feed);

  final TransitFeed feed;

  @override
  Future<TransitFeed> loadLatest(AstrologyMode mode) async => feed;
}

class _NotificationCardAuditPreview extends StatelessWidget {
  const _NotificationCardAuditPreview({required this.notification});

  final NotificationEntity notification;

  @override
  Widget build(BuildContext context) => NotificationCard(
    notification: notification,
    onTap: () => AppBottomSheet.show<void>(
      context: context,
      builder: (_) => NotificationDetailSheet(notification: notification),
    ),
  );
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
    id: 'appParchmentSheet',
    name: 'AppParchmentSheet',
    summary:
        'Content-agnostic torn-parchment bottom-sheet shell (Figma '
        '1154:11479): close button pinned above scrollable content',
    states: [
      _AuditState(
        label: 'Short content',
        build: (context) => SizedBox(
          height: 320,
          child: AppParchmentSheet(
            onClose: () {},
            child: const Text('A short line of content.'),
          ),
        ),
      ),
      _AuditState(
        label: 'Long / scrolling content',
        note:
            'Content taller than the shell scrolls beneath the pinned '
            'close button instead of overflowing',
        build: (context) => SizedBox(
          height: 320,
          child: AppParchmentSheet(
            onClose: () {},
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < 12; i++)
                  Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text('Paragraph $i of long scrolling content.'),
                  ),
              ],
            ),
          ),
        ),
      ),
      _AuditState(
        label: 'Near-empty content',
        note: 'Proves the shell holds its shape with nothing to fill it',
        build: (context) => SizedBox(
          height: 320,
          child: AppParchmentSheet(
            onClose: () {},
            child: const SizedBox.shrink(),
          ),
        ),
      ),
      _AuditState(
        label: 'Real sheet, tap to open',
        note:
            'The in-place states above are cropped by this gallery cell\'s '
            'width; this opens the actual modal bottom sheet presentation',
        build: (context) => const _ParchmentSheetOverlayDemo(),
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
      _AuditState(
        label: 'Custom assistant styles',
        build: (context) => AppStreamingMarkdown(
          text: _markdownAuditStructuredSample,
          revealText: false,
          styleSheet: _markdownAuditStyle(context),
        ),
      ),
      _AuditState(
        label: 'Error: retry',
        build: (context) =>
            AppStreamingMarkdown(isError: true, onRetryWhenError: () {}),
      ),
    ],
  ),
  _AuditEntry(
    id: 'appStreamingMarkdownV2',
    name: 'AppStreamingMarkdownV2',
    summary:
        'Local lifelight_markdown renderer with matching custom styles, '
        'streaming indicators, and error UI',
    states: [
      _AuditState(
        label: 'Waiting for the first chunk',
        build: (context) => AppStreamingMarkdownV2(
          text: '',
          isStreaming: true,
          waitingLabel: 'Looking to your chart for insight and guidance',
          indicatorColor: context.appColors.text.onPrimary,
        ),
      ),
      _AuditState(
        label: 'Streaming: short line',
        build: (context) => AppStreamingMarkdownV2(
          text: 'The stars are aligning.',
          isStreaming: true,
          indicatorColor: context.appColors.text.onPrimary,
        ),
      ),
      _AuditState(
        label: 'Streaming: wrapped and formatted',
        build: (context) => AppStreamingMarkdownV2(
          text:
              'Your **Life Map** reveals a grounded direction for today. '
              'Take a moment to notice what matters most right now.',
          isStreaming: true,
          indicatorColor: context.appColors.text.onPrimary,
        ),
      ),
      _AuditState(
        label: 'Finished',
        build: (context) => const AppStreamingMarkdownV2(
          text: 'Your **Life Map** is ready.',
          revealText: false,
        ),
      ),
      _AuditState(
        label: 'Custom assistant styles',
        build: (context) => AppStreamingMarkdownV2(
          text: _markdownAuditStructuredSample,
          revealText: false,
          bodyStyle: _markdownAuditBodyStyle(context),
          styleSheet: _lifelightMarkdownAuditStyle(context),
        ),
      ),
      _AuditState(
        label: 'Error: retry',
        build: (context) =>
            AppStreamingMarkdownV2(isError: true, onRetryWhenError: () {}),
      ),
    ],
  ),
  _AuditEntry(
    id: 'conversationMessageStates',
    name: 'Conversation message states',
    summary:
        'User delivery, the current assistant states, and audit-only V2 previews',
    states: [
      _AuditState(
        label: 'User: sending',
        build: (context) => ConversationUserMessageRow.pending(
          clientMessageId: 'audit-user-sending',
          content: 'Can you explain what I should focus on today?',
          hasFailed: false,
        ),
      ),
      _AuditState(
        label: 'User: send failed',
        build: (context) => ConversationUserMessageRow.pending(
          clientMessageId: 'audit-user-failed',
          content: 'Can you explain what I should focus on today?',
          hasFailed: true,
          onRetry: () {},
        ),
      ),
      _AuditState(
        label: 'Assistant: waiting',
        build: (context) => ConversationAssistantMessageRow(
          message: _conversationAuditMessage(
            id: 'audit-assistant-waiting',
            content: '',
            status: ConversationMessageStatus.queued,
          ),
        ),
      ),
      _AuditState(
        label: 'Assistant: streaming markdown',
        build: (context) => ConversationAssistantMessageRow(
          message: _conversationAuditMessage(
            id: 'audit-assistant-streaming',
            content:
                'Your **Moon placement** suggests a steady, practical next step.',
            status: ConversationMessageStatus.generating,
          ),
        ),
      ),
      _AuditState(
        label: 'Assistant: completed markdown',
        build: (context) => ConversationAssistantMessageRow(
          message: _conversationAuditMessage(
            id: 'audit-assistant-completed',
            content:
                '## Guidance\n\n- Keep the next step small.\n- Review it tonight.',
          ),
        ),
      ),
      _AuditState(
        label: 'Assistant: failed before content',
        build: (context) => ConversationAssistantMessageRow(
          message: _conversationAuditMessage(
            id: 'audit-assistant-empty-failure',
            content: '',
            status: ConversationMessageStatus.failed,
            replyToMessageId: 'audit-user-empty-failure',
          ),
          retryUserMessageId: 'audit-user-empty-failure',
          onRetry: () {},
        ),
      ),
      _AuditState(
        label: 'Assistant: failed with partial markdown',
        build: (context) => ConversationAssistantMessageRow(
          message: _conversationAuditMessage(
            id: 'audit-assistant-partial-failure',
            content: 'The strongest signal is **consistency**, followed by',
            status: ConversationMessageStatus.failed,
            replyToMessageId: 'audit-user-partial-failure',
          ),
          retryUserMessageId: 'audit-user-partial-failure',
          onRetry: () {},
        ),
      ),
      _AuditState(
        label: 'Assistant V2: waiting for the first chunk',
        note: 'Audit-only V2 preview in a conversation-style bubble',
        build: (context) =>
            _conversationV2AuditPreview(context, text: '', isStreaming: true),
      ),
      _AuditState(
        label: 'Assistant V2: streaming markdown',
        note: 'Uses the same content as the current V1 streaming sample',
        build: (context) => _conversationV2AuditPreview(
          context,
          text:
              'Your **Moon placement** suggests a steady, practical next step.',
          isStreaming: true,
        ),
      ),
      _AuditState(
        label: 'Assistant V2: completed markdown',
        build: (context) => _conversationV2AuditPreview(
          context,
          text:
              '## Guidance\n\n- Keep the next step small.\n- Review it tonight.',
        ),
      ),
      _AuditState(
        label: 'Assistant V2: failed before content',
        build: (context) =>
            _conversationV2AuditPreview(context, text: '', isError: true),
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
    id: 'homeTransitOverview',
    name: 'HomeTransitOverview',
    summary: 'Shimmer, loaded, empty and failed feed',
    states: [
      _AuditState(
        label: 'Loading',
        build: (context) => BlocProvider<HomeTransitBloc>(
          create: (_) =>
              HomeTransitBloc(const _AuditTransitRepository(TransitFeed())),
          child: const HomeTransitOverview(mode: AstrologyMode.western),
        ),
      ),
      _AuditState(
        label: 'Loaded',
        build: (context) {
          final event = TransitEvent(
            id: 'audit-moon',
            planet: AstrologyPlanet.moon,
            type: TransitEventType.signChange,
            sign: ZodiacSign.taurus,
            nakshatra: 'Rohini',
            occursAt: DateTime(2026, 9, 25, 9),
          );
          return BlocProvider<HomeTransitBloc>(
            create: (_) => HomeTransitBloc(
              _AuditTransitRepository(TransitFeed(events: [event])),
              initialState: HomeTransitState(
                status: AppBlocStatus.success,
                events: [event],
              ),
            ),
            child: const HomeTransitOverview(mode: AstrologyMode.western),
          );
        },
      ),
      _AuditState(
        label: 'Empty',
        build: (context) => BlocProvider<HomeTransitBloc>(
          create: (_) => HomeTransitBloc(
            const _AuditTransitRepository(TransitFeed()),
            initialState: const HomeTransitState(status: AppBlocStatus.success),
          ),
          child: const HomeTransitOverview(mode: AstrologyMode.western),
        ),
      ),
      _AuditState(
        label: 'Failure',
        build: (context) => BlocProvider<HomeTransitBloc>(
          create: (_) => HomeTransitBloc(
            const _AuditTransitRepository(TransitFeed()),
            initialState: const HomeTransitState(status: AppBlocStatus.failure),
          ),
          child: const HomeTransitOverview(mode: AstrologyMode.western),
        ),
      ),
    ],
  ),
  _AuditEntry(
    id: 'notificationCard',
    name: 'NotificationCard',
    summary: 'Unread and opened notices, including Synastry completion',
    states: [
      for (final unread in [true, false])
        _AuditState(
          label: unread ? 'Unread' : 'Opened',
          build: (context) => _NotificationCardAuditPreview(
            notification: NotificationEntity(
              id: unread ? 'audit-Unread' : 'audit-Opened',
              type: NotificationType.synastryAnswered,
              title: 'Synastry reading ready',
              body: 'Your sealed reading is ready to open.',
              createdAt: DateTime(2026, 9, 25),
              readAt: unread ? null : DateTime(2026, 9, 25),
            ),
          ),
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
                    label: sign.displayName(l10n, mode: AstrologyMode.western),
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
            vedicFactor: KootaFactorEnum.grahaMaitri,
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
            vedicFactor: KootaFactorEnum.nadi,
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
            vedicFactor: KootaFactorEnum.bhakoot,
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
            vedicFactor: KootaFactorEnum.vashya,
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
            vedicFactor: KootaFactorEnum.varna,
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
              vedicFactor: KootaFactorEnum.varna,
              score: 1,
              maxScore: 1,
              detail: 'Compatible varna placement',
            ),
            SynastryKootaScore(
              vedicFactor: KootaFactorEnum.vashya,
              score: 1,
              maxScore: 2,
              detail: 'Partial mutual control',
            ),
            SynastryKootaScore(
              vedicFactor: KootaFactorEnum.tara,
              score: 2,
              maxScore: 3,
              detail: 'Favourable birth-star pairing',
            ),
            SynastryKootaScore(
              vedicFactor: KootaFactorEnum.yoni,
              score: 4,
              maxScore: 4,
              detail: 'Perfect Yoni match',
            ),
            SynastryKootaScore(
              vedicFactor: KootaFactorEnum.grahaMaitri,
              score: 3,
              maxScore: 5,
              detail: 'Friendly planetary lords',
            ),
            SynastryKootaScore(
              vedicFactor: KootaFactorEnum.gana,
              score: 4,
              maxScore: 6,
              detail: 'Compatible temperament',
            ),
            SynastryKootaScore(
              vedicFactor: KootaFactorEnum.bhakoot,
              score: 0,
              maxScore: 7,
              detail: 'Conflicting moon-sign axis',
            ),
            SynastryKootaScore(
              vedicFactor: KootaFactorEnum.nadi,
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
  _AuditEntry(
    id: 'synastryReadingTightConjunctionsCard',
    name: 'SynastryReadingTightConjunctionsCard',
    summary:
        'Tight-conjunction rows with a strength phrase banded off orbDegrees',
    states: [
      _AuditState(
        label: 'All three orb bands',
        note:
            'Renders on its own AppDialogBg parchment — the light backdrop '
            '(default) is the meaningful one. Strength phrase is derived '
            'from orbDegrees, not stored data: < 1.0° exact, 1.0–3.0° '
            'strong, >= 3.0° moderate — shown here side by side',
        build: (context) => const SynastryReadingTightConjunctionsCard(
          mode: AstrologyMode.vedic,
          conjunctions: [
            SynastryTightConjunction(
              planetA: AstrologyPlanet.sun,
              planetB: AstrologyPlanet.moon,
              sign: ZodiacSign.leo,
              orbDegrees: 0.4,
            ),
            SynastryTightConjunction(
              planetA: AstrologyPlanet.venus,
              planetB: AstrologyPlanet.mars,
              sign: ZodiacSign.libra,
              orbDegrees: 2.1,
            ),
            SynastryTightConjunction(
              planetA: AstrologyPlanet.jupiter,
              planetB: AstrologyPlanet.saturn,
              sign: ZodiacSign.aquarius,
              orbDegrees: 4.8,
            ),
          ],
        ),
      ),
      _AuditState(
        label: 'Single row',
        build: (context) => const SynastryReadingTightConjunctionsCard(
          mode: AstrologyMode.vedic,
          conjunctions: [
            SynastryTightConjunction(
              planetA: AstrologyPlanet.mercury,
              planetB: AstrologyPlanet.rahu,
              sign: ZodiacSign.gemini,
              orbDegrees: 1.6,
            ),
          ],
        ),
      ),
      _AuditState(
        label: 'Long planet name / long sign',
        note:
            'The left column is Flexible specifically to survive a row '
            'this long without overflowing',
        build: (context) => const SynastryReadingTightConjunctionsCard(
          mode: AstrologyMode.vedic,
          conjunctions: [
            SynastryTightConjunction(
              planetA: AstrologyPlanet.rahu,
              planetB: AstrologyPlanet.ketu,
              sign: ZodiacSign.purvaBhadrapadaNakshatra,
              orbDegrees: 3.2,
            ),
          ],
        ),
      ),
    ],
  ),
  _AuditEntry(
    id: 'synastryReadingOverviewCard',
    name: 'SynastryReadingOverviewCard',
    summary:
        'Lagna comparison headline/supporting line, now hosting the SSE '
        'narrative inside the parchment. The streaming states below '
        'animate, so a static screenshot of this gallery will not tell '
        'the whole story',
    states: [
      _AuditState(
        label: 'Settled narrative',
        note:
            'Renders on its own AppDialogBg parchment — the light backdrop '
            '(default) is the meaningful one',
        build: (context) => const SynastryReadingOverviewCard(
          lagnaComparison: _differingLagnaComparison,
          partnerName: 'Hoang',
          mode: AstrologyMode.vedic,
          resultText: _overviewNarrativeSample,
        ),
      ),
      _AuditState(
        label: 'Waiting for the first chunk',
        note:
            'isStreaming with no text yet — the only state where the '
            'animated dots render alone. This production V1 card uses the '
            'light-surface indicator colour; V2 equivalents are shown below.',
        build: (context) => const SynastryReadingOverviewCard(
          lagnaComparison: _differingLagnaComparison,
          partnerName: 'Hoang',
          mode: AstrologyMode.vedic,
          isStreaming: true,
        ),
      ),
      _AuditState(
        label: 'Streaming: short line',
        note: 'A partial first sentence, cut before any markdown syntax',
        build: (context) => SynastryReadingOverviewCard(
          lagnaComparison: _differingLagnaComparison,
          partnerName: 'Hoang',
          mode: AstrologyMode.vedic,
          streamedText: _overviewStreamingSample.substring(0, 65),
          isStreaming: true,
        ),
      ),
      _AuditState(
        label: 'Streaming: long content',
        note:
            'Enough text to grow the card well past Figma\'s fixed 345pt '
            'sample, to check the parchment stretches with it instead of '
            'clipping/overlapping the corner sparkle',
        build: (context) => const SynastryReadingOverviewCard(
          lagnaComparison: _differingLagnaComparison,
          partnerName: 'Hoang',
          mode: AstrologyMode.vedic,
          streamedText: _overviewStreamingSample,
          isStreaming: true,
        ),
      ),
      _AuditState(
        label: 'Streaming: mid-markdown syntax',
        note:
            'Cuts inside the heading\'s "##" syntax — a streamed markdown '
            'surface receives partial syntax on nearly every frame, so '
            'this checks it renders sanely instead of flickering into '
            'raw asterisks/hashes',
        build: (context) => SynastryReadingOverviewCard(
          lagnaComparison: _differingLagnaComparison,
          partnerName: 'Hoang',
          mode: AstrologyMode.vedic,
          streamedText: _overviewStreamingSample.substring(0, 15),
          isStreaming: true,
        ),
      ),
      _AuditState(
        label: 'Streaming: settled',
        note: 'isStreaming: false with the full text — the post-stream state',
        build: (context) => const SynastryReadingOverviewCard(
          lagnaComparison: _differingLagnaComparison,
          partnerName: 'Hoang',
          mode: AstrologyMode.vedic,
          resultText: _overviewStreamingSample,
        ),
      ),
      _AuditState(
        label: 'No narrative yet',
        note:
            'Both resultText and streamedText null — proves the card still '
            'renders its Lagna headline/supporting line on their own',
        build: (context) => const SynastryReadingOverviewCard(
          lagnaComparison: _differingLagnaComparison,
          partnerName: 'Hoang',
          mode: AstrologyMode.vedic,
        ),
      ),
      _AuditState(
        label: 'Same-sign Lagna',
        note:
            'sameSign switches the supporting line to a different '
            'localized relationship string',
        build: (context) => const SynastryReadingOverviewCard(
          lagnaComparison: _sameSignLagnaComparison,
          partnerName: 'Hoang',
          mode: AstrologyMode.vedic,
        ),
      ),
      _AuditState(
        label: 'V2 narrative: waiting for the first chunk',
        note: 'Audit-only V2 preview styled for the same light parchment',
        build: (context) => _synastryOverviewV2AuditPreview(
          context,
          text: '',
          isStreaming: true,
        ),
      ),
      _AuditState(
        label: 'V2 narrative: streaming markdown',
        note: 'Same partial markdown sample as the production V1 card',
        build: (context) => _synastryOverviewV2AuditPreview(
          context,
          text: _overviewStreamingSample.substring(0, 65),
          isStreaming: true,
        ),
      ),
      _AuditState(
        label: 'V2 narrative: settled markdown',
        build: (context) => _synastryOverviewV2AuditPreview(
          context,
          text: _overviewStreamingSample,
        ),
      ),
    ],
  ),
  _AuditEntry(
    id: 'synastryReadingHeader',
    name: 'SynastryReadingHeader',
    summary: 'Ashta Koota score badge over the pair identity row',
    states: [
      _AuditState(
        label: 'Resolved partner name',
        note:
            'Renders directly on the dark tab ground, unlike the parchment '
            'cards above — switch to the dark backdrop to check it '
            'accurately',
        build: (context) => SynastryReadingHeader(
          result: _synastryHeaderResultSample(total: 15, maxTotal: 34),
          partnerName: 'Hoang',
        ),
      ),
      _AuditState(
        label: 'Null partner name',
        note:
            'Falls back to the generic label. Renders directly on the dark '
            'tab ground — switch to the dark backdrop to check it '
            'accurately',
        build: (context) => SynastryReadingHeader(
          result: _synastryHeaderResultSample(total: 15, maxTotal: 34),
        ),
      ),
      _AuditState(
        label: 'Long partner name',
        note:
            'The identity row must not overflow. Renders directly on the '
            'dark tab ground — switch to the dark backdrop to check it '
            'accurately',
        build: (context) => SynastryReadingHeader(
          result: _synastryHeaderResultSample(total: 15, maxTotal: 34),
          partnerName:
              'A very long partner name meant to stress the identity row '
              'width available under the score badge',
        ),
      ),
      _AuditState(
        label: 'Low score vs near-max score',
        note:
            'Two ratios side by side so the badge\'s gold-achieved/plain-'
            'white-remainder runs are visible at more than one value. '
            'Renders directly on the dark tab ground — switch to the dark '
            'backdrop to check it accurately',
        build: (context) => Column(
          children: [
            SynastryReadingHeader(
              result: _synastryHeaderResultSample(total: 3, maxTotal: 36),
              partnerName: 'Hoang',
            ),
            SizedBox(height: AppSpacing.xl),
            SynastryReadingHeader(
              result: _synastryHeaderResultSample(total: 33, maxTotal: 36),
              partnerName: 'Hoang',
            ),
          ],
        ),
      ),
    ],
  ),
  _AuditEntry(
    id: 'synastryReadingKootaCard',
    name: 'SynastryReadingKootaCard',
    summary:
        'One Ashta Koota factor card for the Overview tab, distinct from '
        'the compact SynastryReadingKootaRow already catalogued above',
    states: [
      _AuditState(
        label: 'Normal factor',
        note:
            'Sits on its own AppBtnBg frame — the light backdrop (default) '
            'is the meaningful one',
        build: (context) => const SynastryReadingKootaCard(
          score: SynastryKootaScore(
            vedicFactor: KootaFactorEnum.grahaMaitri,
            score: 3,
            maxScore: 5,
            detail: 'Friendly planetary lords',
          ),
        ),
      ),
      _AuditState(
        label: 'Fractional score',
        note: 'score/maxScore are num — must render "0.5/2", not "0.5/2.0"',
        build: (context) => const SynastryReadingKootaCard(
          score: SynastryKootaScore(
            vedicFactor: KootaFactorEnum.vashya,
            score: 0.5,
            maxScore: 2,
            detail: 'Partial mutual control',
          ),
        ),
      ),
      _AuditState(
        label: 'Long detail line',
        build: (context) => const SynastryReadingKootaCard(
          score: SynastryKootaScore(
            vedicFactor: KootaFactorEnum.nadi,
            score: 6,
            maxScore: 8,
            detail:
                'Mostly compatible Nadi placement, with one supporting '
                'planetary influence that softens the small remaining gap '
                'between the two birth charts',
          ),
        ),
      ),
    ],
  ),
  _AuditEntry(
    id: 'synastryReadingNarrative',
    name: 'SynastryReadingNarrative',
    summary:
        'The generated Synastry narrative inside the light parchment overview '
        'card',
    states: [
      _AuditState(
        label: 'Light surface (inside the overview card)',
        note:
            'Hosted inside SynastryReadingOverviewCard\'s parchment — the '
            'light backdrop (default) is the meaningful one',
        build: (context) => const SynastryReadingNarrative(
          resultText: _overviewNarrativeSample,
        ),
      ),
      _AuditState(
        label: 'Dropped stream',
        note:
            'isStreaming: false with resultText set degrades to the full '
            'settled text rather than a truncated one',
        build: (context) => SynastryReadingNarrative(
          resultText: _overviewNarrativeSample,
          streamedText: _overviewNarrativeSample.substring(0, 40),
        ),
      ),
    ],
  ),
];

ConversationMessage _conversationAuditMessage({
  required String id,
  required String content,
  ConversationMessageStatus status = ConversationMessageStatus.completed,
  String? replyToMessageId,
}) => ConversationMessage(
  id: id,
  role: ConversationMessageRole.assistant,
  content: content,
  status: status,
  isComplete: status == ConversationMessageStatus.completed,
  createdAt: DateTime.utc(2026, 9, 26, 10, 30),
  latestEventSequence: 1,
  replyToMessageId: replyToMessageId,
);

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

/// A realistic multi-sentence narrative for the `synastryReadingOverviewCard`
/// and `synastryReadingNarrative` audit entries — not "lorem", since these
/// widgets stream/reveal real prose.
const _overviewNarrativeSample =
    'Your Leo Ascendant and Hoang\'s Scorpio Ascendant sit in a friendly '
    'planetary relationship, which tends to soften first impressions and '
    'build trust quickly. Both signs share a fixed-sign steadiness, so '
    'once this bond settles it is unlikely to waver on small things. '
    'Expect the most friction around independence versus togetherness — '
    'Leo wants to be seen, Scorpio wants to go deep, and the pairing works '
    'best when you let each other do both.';

/// A realistic multi-sentence narrative containing markdown syntax (a `##`
/// heading and a `**bold**` run), for the `synastryReadingOverviewCard`
/// entry's streaming-lifecycle states — a streamed markdown surface
/// receives partial `##`/`**` syntax on nearly every frame, which
/// [_overviewNarrativeSample]'s plain prose never exercises.
const _overviewStreamingSample =
    '## Where You Meet\n\n'
    'Your Leo Ascendant and Hoang\'s Scorpio Ascendant sit in a **friendly '
    'planetary relationship**, which tends to soften first impressions and '
    'build trust quickly. Both signs share a fixed-sign steadiness, so once '
    'this bond settles it is unlikely to waver on small things. Expect the '
    'most friction around independence versus togetherness — Leo wants to '
    'be seen, Scorpio wants to go deep, and the pairing works best when you '
    'let each other do both.';

/// Differing Lagna signs (friendly lords), for the `synastryReadingOverviewCard`
/// audit entry's non-same-sign states.
const _differingLagnaComparison = SynastryLagnaComparison(
  signA: ZodiacSign.leo,
  signB: ZodiacSign.scorpio,
  sameSign: false,
  lordRelationship: SynastryLordRelationship.friend,
);

/// Same Lagna sign, for the `synastryReadingOverviewCard` audit entry's
/// same-sign state, which takes a different localized relationship string.
const _sameSignLagnaComparison = SynastryLagnaComparison(
  signA: ZodiacSign.leo,
  signB: ZodiacSign.leo,
  sameSign: true,
  lordRelationship: SynastryLordRelationship.same,
);

/// A `SynastryCompatibilityResult` fixture for the `synastryReadingHeader`
/// audit entry, with only the achieved/max score varied per state.
SynastryCompatibilityResult _synastryHeaderResultSample({
  required int total,
  required int maxTotal,
}) => SynastryCompatibilityResult(
  mode: AstrologyMode.vedic,
  partnerA: const SynastryPartnerInfo(
    birthInfo: SynastryBirthInfo(
      date: '1992-04-18',
      time: '07:30:00',
      place: 'Hanoi',
      latitude: 21.0285,
      longitude: 105.8542,
      timezone: 'Asia/Ho_Chi_Minh',
    ),
    ascSign: 'Leo',
  ),
  partnerB: const SynastryPartnerInfo(
    birthInfo: SynastryBirthInfo(
      date: '1990-01-02',
      time: '08:00:00',
      place: 'Hanoi',
      latitude: 21.0285,
      longitude: 105.8542,
      timezone: 'Asia/Ho_Chi_Minh',
    ),
    ascSign: 'Scorpio',
  ),
  ashtaKoota: SynastryAshtaKoota(
    scores: const [
      SynastryKootaScore(
        vedicFactor: KootaFactorEnum.varna,
        score: 1,
        maxScore: 1,
        detail: 'Same varna',
      ),
    ],
    total: total,
    maxTotal: maxTotal,
  ),
  synastry: const SynastryFacts(
    lagnaComparison: _differingLagnaComparison,
    houseOverlay: [],
    crossAspects: [],
    tightConjunctions: [],
  ),
);

/// Opens [AppParchmentSheet] the way a real caller would: hosted inside the
/// existing [AppBottomSheet.show] presentation helper, not the shell trying
/// to present itself.
class _ParchmentSheetOverlayDemo extends StatelessWidget {
  const _ParchmentSheetOverlayDemo();

  @override
  Widget build(BuildContext context) => AppButton(
    label: 'Open parchment sheet',
    onPressed: () => AppBottomSheet.show<void>(
      context: context,
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: 0.6,
        child: AppParchmentSheet(
          onClose: () => Navigator.of(sheetContext).pop(),
          child: const Text(
            'This demonstrates the shell inside the real modal bottom '
            'sheet presentation, at full sheet width.',
          ),
        ),
      ),
    ),
  );
}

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
class _CardSelectOptionDemo extends StatelessWidget {
  const _CardSelectOptionDemo();

  @override
  Widget build(BuildContext context) =>
      BlocProvider<ComponentAuditSelectionCubit>(
        create: (_) => ComponentAuditSelectionCubit(),
        child: BlocBuilder<ComponentAuditSelectionCubit, int>(
          builder: (context, selected) {
            const labels = ['Know exactly', 'Only know approximate time'];
            return Column(
              children: [
                for (var index = 0; index < labels.length; index++) ...[
                  if (index > 0) SizedBox(height: AppSpacing.sm),
                  AppCardSelectOption(
                    label: labels[index],
                    selected: index == selected,
                    showTrailingIcon: true,
                    onTap: () => context
                        .read<ComponentAuditSelectionCubit>()
                        .select(index),
                  ),
                ],
              ],
            );
          },
        ),
      );
}

/// The nav bar is stateless, so the gallery owns the selected index.
class _BottomNavDemo extends StatelessWidget {
  const _BottomNavDemo();

  @override
  Widget build(BuildContext context) =>
      BlocProvider<ComponentAuditSelectionCubit>(
        create: (_) => ComponentAuditSelectionCubit(),
        child: BlocBuilder<ComponentAuditSelectionCubit, int>(
          builder: (context, selected) => AppBottomNav(
            selectedIndex: selected,
            onTap: context.read<ComponentAuditSelectionCubit>().select,
          ),
        ),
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
class _CheckboxDemo extends StatelessWidget {
  const _CheckboxDemo();

  @override
  Widget build(
    BuildContext context,
  ) => BlocProvider<ComponentAuditCheckboxCubit>(
    create: (_) => ComponentAuditCheckboxCubit(),
    child:
        BlocBuilder<ComponentAuditCheckboxCubit, ({bool first, bool second})>(
          builder: (context, values) {
            final cubit = context.read<ComponentAuditCheckboxCubit>();
            return Row(
              children: [
                AppCheckbox(
                  value: values.first,
                  onChanged: (value) => cubit.setFirst(value: value),
                ),
                SizedBox(width: AppSpacing.lg),
                AppCheckbox(
                  value: values.second,
                  onChanged: (value) => cubit.setSecond(value: value),
                ),
                SizedBox(width: AppSpacing.lg),
                Text(
                  'Tap to toggle',
                  style: AppTypography.of(context).label.small,
                ),
              ],
            );
          },
        ),
  );
}

const _markdownAuditStructuredSample =
    '## A steady next step\n\n'
    'Your **Life Map** points toward a thoughtful choice.\n\n'
    '- Keep the first step small.\n'
    '- Notice how it feels.\n\n'
    '> Give yourself room to adjust as you learn.\n\n'
    '[Review your chart](https://example.com) when you are ready.';

Widget _conversationV2AuditPreview(
  BuildContext context, {
  required String text,
  bool isStreaming = false,
  bool isError = false,
}) {
  final colors = context.appColors;
  return DecoratedBox(
    decoration: BoxDecoration(
      color: colors.surface.assistantBubble,
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(AppRadius.xs),
        topRight: Radius.circular(AppRadius.lg),
        bottomLeft: Radius.circular(AppRadius.lg),
        bottomRight: Radius.circular(AppRadius.lg),
      ),
      border: Border.fromBorderSide(
        BorderSide(color: colors.text.yellow.primary.withValues(alpha: 0.16)),
      ),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: AppStreamingMarkdownV2(
        text: text,
        isStreaming: isStreaming,
        bodyStyle: _markdownAuditBodyStyle(context),
        styleSheet: _lifelightMarkdownAuditStyle(context),
        waitingLabel: 'Looking to your chart for insight and guidance',
        indicatorColor: colors.text.base.white,
        isError: isError,
        errorSurface: StreamingErrorSurface.conversationDark,
        onRetryWhenError: isError ? () {} : null,
      ),
    ),
  );
}

Widget _synastryOverviewV2AuditPreview(
  BuildContext context, {
  required String text,
  bool isStreaming = false,
}) {
  final l10n = AppLocalizations.of(context)!;
  final colors = context.appColors;
  final typography = context.textTheme;
  final body = _synastryV2AuditBodyStyle(context);
  final heading = body.copyWith(fontWeight: FontWeight.w600);
  final signA = _differingLagnaComparison.signA.displayName(
    l10n,
    mode: AstrologyMode.vedic,
  );
  final signB = _differingLagnaComparison.signB.displayName(
    l10n,
    mode: AstrologyMode.vedic,
  );

  return SizedBox(
    width: double.infinity,
    child: Stack(
      children: [
        const Positioned.fill(child: AppDialogBg()),
        Positioned(
          bottom: 0,
          right: 0,
          child: IgnorePointer(
            child: Assets.images.synastry.imageSynastryOverviewSparkle.image(
              width: 52.w,
              height: 64.h,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(
            top: 24.r,
            right: AppSpacing.lg,
            bottom: 64.h,
            left: AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.synastryReadingOverviewLabel,
                textAlign: TextAlign.center,
                style: typography.body.text2.semibold.copyWith(
                  color: colors.text.darkBlue.primary,
                  fontSize: 20.sp,
                ),
              ),
              SizedBox(height: AppSpacing.xl),
              Text(
                l10n.synastryReadingOverviewHeadline(signA, 'Hoang', signB),
                textAlign: TextAlign.center,
                style: typography.body.text3Intrinsic.medium.copyWith(
                  color: colors.text.darkBlue.primary,
                ),
              ),
              SizedBox(height: AppSpacing.lg),
              Text(
                l10n.synastryReadingOverviewSupportingLine(
                  'Hoang',
                  l10n.synastryLordRelationshipFriend,
                ),
                textAlign: TextAlign.center,
                style: typography.body.text4Intrinsic.copyWith(
                  color: colors.text.darkBlue.primary,
                ),
              ),
              SizedBox(height: AppSpacing.lg),
              AppStreamingMarkdownV2(
                text: text,
                isStreaming: isStreaming,
                textAlign: TextAlign.center,
                bodyStyle: body,
                styleSheet: _synastryV2AuditStyle(context, body),
                indicatorColor: colors.text.onPrimary,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

TextStyle _synastryV2AuditBodyStyle(BuildContext context) =>
    AppTypography.of(context).body.text4Intrinsic.copyWith(
      color: context.appColors.text.darkBlue.primary,
      height: 1.4,
    );

LifelightMarkdownStyleSheet _synastryV2AuditStyle(
  BuildContext context,
  TextStyle body,
) {
  final heading = body.copyWith(fontWeight: FontWeight.w600);
  EdgeInsets headingPadding(double top) =>
      EdgeInsets.only(top: top, bottom: AppSpacing.xs);

  return LifelightMarkdownStyleSheet(
    blockSpacing: 10.r,
    strongStyle: heading,
    emphasisStyle: body.copyWith(fontStyle: FontStyle.italic),
    heading: HeadingStyle(
      showDivider: false,
      levelTextStyles: {
        1: heading.copyWith(fontSize: body.fontSize! * 1.28),
        2: heading.copyWith(fontSize: body.fontSize! * 1.18),
        3: heading.copyWith(fontSize: body.fontSize! * 1.10),
        4: heading,
        5: heading,
        6: heading,
      },
      levelPaddings: {
        1: headingPadding(AppSpacing.md),
        2: headingPadding(AppSpacing.md),
        3: headingPadding(AppSpacing.sm),
        4: headingPadding(AppSpacing.sm),
        5: headingPadding(AppSpacing.sm),
        6: headingPadding(AppSpacing.sm),
      },
    ),
    list: ListStyle(
      bulletColor: body.color,
      markerTextStyle: body,
      indent: AppSpacing.lg,
      gapAfterMarker: AppSpacing.sm,
    ),
  );
}

TextStyle _markdownAuditBodyStyle(BuildContext context) {
  final colors = context.appColors;
  return AppTypography.of(context).body.text4Intrinsic.copyWith(
    color: colors.text.base.white.withValues(alpha: 0.84),
    height: 1.5,
  );
}

MarkdownStyleSheet _markdownAuditStyle(BuildContext context) {
  final colors = context.appColors;
  final body = _markdownAuditBodyStyle(context);
  final headingColor = colors.text.base.white.withValues(alpha: 0.95);
  final heading = body.copyWith(
    fontWeight: FontWeight.w600,
    color: headingColor,
  );
  EdgeInsets headingPadding(double top) =>
      EdgeInsets.only(top: top, bottom: AppSpacing.xs);

  return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
    p: body,
    h1: heading.copyWith(fontSize: body.fontSize! * 1.25),
    h2: heading.copyWith(fontSize: body.fontSize! * 1.15),
    h3: heading.copyWith(fontSize: body.fontSize! * 1.07),
    h4: heading,
    h5: heading,
    h6: heading,
    h1Padding: headingPadding(AppSpacing.md),
    h2Padding: headingPadding(AppSpacing.md),
    h3Padding: headingPadding(AppSpacing.sm),
    h4Padding: headingPadding(AppSpacing.sm),
    h5Padding: headingPadding(AppSpacing.sm),
    h6Padding: headingPadding(AppSpacing.sm),
    strong: body.copyWith(fontWeight: FontWeight.bold, color: headingColor),
    em: body.copyWith(
      fontStyle: FontStyle.italic,
      color: body.color!.withValues(alpha: 0.9),
    ),
    listBullet: body.copyWith(color: headingColor),
    listIndent: AppSpacing.lg,
    listBulletPadding: EdgeInsets.only(right: AppSpacing.sm),
    blockquote: body.copyWith(
      color: colors.text.base.white.withValues(alpha: 0.72),
      fontStyle: FontStyle.italic,
    ),
    blockquotePadding: EdgeInsets.only(
      left: AppSpacing.md,
      top: AppSpacing.xs,
      bottom: AppSpacing.xs,
    ),
    blockquoteDecoration: BoxDecoration(
      border: Border(
        left: BorderSide(color: colors.border.secondary, width: 2.w),
      ),
    ),
    tableHead: heading,
    tableBody: body,
    a: body.copyWith(
      color: headingColor,
      decoration: TextDecoration.underline,
      decorationColor: headingColor.withValues(alpha: 0.6),
    ),
    pPadding: EdgeInsets.zero,
    blockSpacing: 10.r,
  );
}

LifelightMarkdownStyleSheet _lifelightMarkdownAuditStyle(BuildContext context) {
  final colors = context.appColors;
  final body = _markdownAuditBodyStyle(context);
  final headingColor = colors.text.base.white.withValues(alpha: 0.95);
  final heading = body.copyWith(
    fontWeight: FontWeight.w600,
    color: headingColor,
  );
  EdgeInsets headingPadding(double top) =>
      EdgeInsets.only(top: top, bottom: AppSpacing.xs);

  return LifelightMarkdownStyleSheet(
    blockSpacing: 10.r,
    strongStyle: heading.copyWith(fontWeight: FontWeight.bold),
    emphasisStyle: body.copyWith(
      fontStyle: FontStyle.italic,
      color: body.color!.withValues(alpha: 0.9),
    ),
    heading: HeadingStyle(
      showDivider: false,
      levelTextStyles: {
        1: heading.copyWith(fontSize: body.fontSize! * 1.25),
        2: heading.copyWith(fontSize: body.fontSize! * 1.15),
        3: heading.copyWith(fontSize: body.fontSize! * 1.07),
        4: heading,
        5: heading,
        6: heading,
      },
      levelPaddings: {
        1: headingPadding(AppSpacing.md),
        2: headingPadding(AppSpacing.md),
        3: headingPadding(AppSpacing.sm),
        4: headingPadding(AppSpacing.sm),
        5: headingPadding(AppSpacing.sm),
        6: headingPadding(AppSpacing.sm),
      },
    ),
    list: ListStyle(
      bulletColor: headingColor,
      markerTextStyle: body.copyWith(color: headingColor),
      indent: AppSpacing.lg,
      gapAfterMarker: AppSpacing.sm,
    ),
    blockQuote: BlockQuoteStyle(
      barWidth: 2.w,
      barColor: colors.border.secondary,
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        top: AppSpacing.xs,
        bottom: AppSpacing.xs,
      ),
      margin: EdgeInsets.zero,
      textStyle: body.copyWith(
        color: colors.text.base.white.withValues(alpha: 0.72),
        fontStyle: FontStyle.italic,
      ),
    ),
    table: TableStyle(headerTextStyle: heading),
    link: LinkStyle(
      color: headingColor,
      decoration: TextDecoration.underline,
      decorationColor: headingColor.withValues(alpha: 0.6),
    ),
  );
}
