import 'dart:math' show max;

import 'package:astara/presentation/film/film_screen/widgets/film_event_detail.dart';
import 'package:astara/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/domain/film/film_preferences.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_header.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_reading_panel.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_sky_panel.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_upcoming_panel.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:astara/presentation/film/settings/film_settings_screen.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_explore_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Flutter controls over the retained WebView. Empty space passes touch to 3D.
class FilmChrome extends StatefulWidget {
  const FilmChrome({
    required this.ui,
    required this.action,
    this.onOpenSidebar,
    this.onOpenProfile,
    this.onCloseUpcoming,
    this.voice = FilmReadingVoice.en,
    this.lineStyle = FilmLineStyle.blue,
    this.onVoiceChanged,
    this.onStyleChanged,
    this.onSettingsVisibilityChanged,
    super.key,
  });
  final ValueListenable<FilmUiState?> ui;
  final FilmCommand action;
  final VoidCallback? onOpenSidebar;
  final VoidCallback? onOpenProfile;
  final VoidCallback? onCloseUpcoming;
  final FilmReadingVoice voice;
  final FilmLineStyle lineStyle;
  final Future<void> Function(FilmReadingVoice, ValueChanged<double>)?
  onVoiceChanged;
  final Future<void> Function(FilmLineStyle)? onStyleChanged;
  final ValueChanged<bool>? onSettingsVisibilityChanged;

  @override
  State<FilmChrome> createState() => _FilmChromeState();
}

class _FilmChromeState extends State<FilmChrome> {
  final _stage = GlobalKey();
  final _header = GlobalKey();
  final _panel = GlobalKey();
  List<double>? _lastFrame;
  bool _measurePending = false;
  bool _settingsOpen = false;

  Future<void> _openSettings() async {
    if (_settingsOpen) return;
    _settingsOpen = true;
    widget.onSettingsVisibilityChanged?.call(true);
    try {
      await Navigator.of(context, rootNavigator: true).push<void>(
        MaterialPageRoute(
          builder: (_) => FilmSettingsScreen(
            voice: widget.voice,
            lineStyle: widget.lineStyle,
            onVoiceChanged: widget.onVoiceChanged,
            onStyleChanged: widget.onStyleChanged,
          ),
        ),
      );
    } finally {
      _settingsOpen = false;
      if (mounted) widget.onSettingsVisibilityChanged?.call(false);
    }
  }

  void _measureFrame(FilmUiState? ui) {
    if (ui == null ||
        !ui.active ||
        ui.focused ||
        ui.view == FilmView.opening ||
        ui.view == FilmView.closing) {
      _lastFrame = null;
      return;
    }
    if (_measurePending) return;
    _measurePending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measurePending = false;
      if (!mounted) return;
      final stage = _stage.currentContext?.findRenderObject();
      final header = _header.currentContext?.findRenderObject();
      final panel = _panel.currentContext?.findRenderObject();
      if (stage is! RenderBox ||
          header is! RenderBox ||
          panel is! RenderBox ||
          !stage.hasSize ||
          !header.hasSize ||
          !panel.hasSize) {
        return;
      }
      final frame = [
        stage.size.width,
        stage.size.height,
        header.localToGlobal(Offset(0, header.size.height), ancestor: stage).dy,
        panel.localToGlobal(Offset.zero, ancestor: stage).dy,
      ];
      if (listEquals(_lastFrame, frame)) return;
      _lastFrame = frame;
      widget.action(FilmAction.frame, frame);
    });
  }

  void _showMenu(FilmUiState? ui) {
    final l10n = AppLocalizations.of(context)!;
    final data = ui?.data ?? const <String, dynamic>{};
    final locked = data.flag('locked');
    final labels = ui?.labels ?? const <String, dynamic>{};
    AppBottomSheet.show<void>(
      context: context,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      builder: (sheetContext) {
        Widget item(
          String label,
          IconData icon,
          VoidCallback action, {
          Key? key,
        }) => ListTile(
          key: key,
          leading: Icon(icon),
          title: Text(label),
          onTap: () {
            Navigator.of(sheetContext).pop();
            action();
          },
        );
        return Material(
          color: Theme.of(sheetContext).colorScheme.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: ListView(
              shrinkWrap: true,
              children: [
                if (ui != null) ...[
                  item(
                    labels.text('focusView'),
                    Icons.fullscreen,
                    () => widget.action(FilmAction.focus, true),
                    key: FilmKey.focus,
                  ),
                  if (!locked && data.flag('skyEnabled'))
                    item(
                      labels.text('sky'),
                      Icons.auto_awesome_outlined,
                      () => widget.action(FilmAction.sky),
                      key: FilmKey.sky,
                    ),
                  if (data.flag('skyEnabled') &&
                      ui.view != FilmView.overview &&
                      ui.view != FilmView.reading)
                    item(
                      labels.text('chart'),
                      Icons.public,
                      () => widget.action(FilmAction.chart),
                    ),
                  if (!locked && data.flag('upcomingEnabled'))
                    item(
                      labels.text('upcoming'),
                      Icons.event_outlined,
                      () => widget.action(FilmAction.upcoming),
                      key: FilmKey.upcoming,
                    ),
                  if (data.flag('hasAspects'))
                    item(
                      labels.text('aspects'),
                      data.flag('showAspects') ? Icons.check : Icons.gesture,
                      () => widget.action(FilmAction.aspects),
                    ),
                  item(
                    labels.text('sound'),
                    data.flag('muted')
                        ? Icons.volume_off_outlined
                        : Icons.volume_up_outlined,
                    () => widget.action(FilmAction.mute),
                  ),
                  item(
                    l10n.filmImageInformation,
                    Icons.info_outline,
                    () => widget.action(FilmAction.credits),
                  ),
                ],
                if (widget.onOpenProfile case final VoidCallback openProfile)
                  item(
                    l10n.bottomNavProfile,
                    Icons.person_outline,
                    openProfile,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    return ValueListenableBuilder(
      valueListenable: widget.ui,
      builder: (context, ui, _) {
        if (widget.onCloseUpcoming case final close?) {
          return FilmEventDetail(
            state: ui,
            action: widget.action,
            onBack: close,
            onSettings: _openSettings,
          );
        }
        return LayoutBuilder(
          builder: (context, bounds) {
            _measureFrame(ui);
            final opening = ui?.view == FilmView.opening;
            final insetReading =
                ui != null &&
                !ui.focused &&
                (ui.view == FilmView.overview || ui.view == FilmView.reading);
            final panel = switch (ui?.view) {
              FilmView.sky => FilmSkyPanel(state: ui!, action: widget.action),
              FilmView.upcoming => FilmUpcomingPanel(
                state: ui!,
                action: widget.action,
              ),
              null => const SizedBox.shrink(),
              _ => FilmReadingPanel(state: ui!, action: widget.action),
            };
            return Stack(
              key: _stage,
              fit: StackFit.expand,
              children: [
                //* Film Header Section: Current chart and native navigation.
                if (!opening)
                  Align(
                    alignment: Alignment.topCenter,
                    child: SafeArea(
                      bottom: false,
                      child: ConstrainedBox(
                        key: _header,
                        constraints: BoxConstraints(maxWidth: context.w(560)),
                        child: FilmHeader(
                          state: ui,
                          onOpenSidebar: widget.onOpenSidebar,
                          onOpenMenu: ui?.focused ?? false
                              ? () => widget.action(FilmAction.focus, false)
                              : _openSettings,
                          onExplore: ui == null || ui.data.flag('locked')
                              ? null
                              : () => widget.action(FilmAction.readings, true),
                        ),
                      ),
                    ),
                  ),
                //* Film Panel Section: Controls for the active scene.
                if (ui != null)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: SafeArea(
                      top: false,
                      bottom: ui.focused || ui.view == FilmView.closing,
                      child:
                          NotificationListener<SizeChangedLayoutNotification>(
                            onNotification: (_) {
                              _measureFrame(ui);
                              return false;
                            },
                            child: Padding(
                              padding: insetReading
                                  ? EdgeInsets.fromLTRB(
                                      AppSpacing.md,
                                      0,
                                      AppSpacing.md,
                                      max(
                                        MediaQuery.paddingOf(context).bottom,
                                        AppSpacing.md,
                                      ),
                                    )
                                  : EdgeInsets.zero,
                              child: ConstrainedBox(
                                key: _panel,
                                constraints: BoxConstraints(
                                  maxWidth: context.w(560),
                                  maxHeight: bounds.maxHeight * 0.56,
                                ),
                                child: SizeChangedLayoutNotifier(child: panel),
                              ),
                            ),
                          ),
                    ),
                  ),
                if (ui != null && ui.data.flag('drawer'))
                  FilmExploreSheet(
                    state: ui,
                    action: widget.action,
                    onTools: () {
                      widget.action(FilmAction.readings, false);
                      _showMenu(ui);
                    },
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
