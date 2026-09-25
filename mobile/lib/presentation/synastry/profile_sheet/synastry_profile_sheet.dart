import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/date_picker/app_date_picker_sheet.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_sheet.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/bloc/create_synastry_profile_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/widgets/synastry_profile_birth_date_section.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/widgets/synastry_profile_birth_place_section.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/widgets/synastry_profile_birth_time_section.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/widgets/synastry_profile_gender_section.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/widgets/synastry_profile_name_section.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/widgets/synastry_profile_sheet_header.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/widgets/synastry_profile_window_section.dart';

/// Creates a partner profile from one typed, BLoC-owned form state.
const _figmaFieldGap = 20.0;

class SynastryProfileSheet extends StatelessWidget {
  const SynastryProfileSheet({
    required this.onSave,
    this.autofillInDebug = true,
    super.key,
  });

  /// Whether a debug build pre-fills the form with a sample partner.
  ///
  /// Convenient when exercising the flow by hand, but it makes every field
  /// valid on open, so tests that drive the form themselves pass false.
  final bool autofillInDebug;

  /// Receives the partner to create plus the reading settings chosen
  /// alongside it, since saving also sends the reading.
  final void Function(
    CreateSynastryProfile input,
    SynastryRelationshipIntent intent,
    SynastryWindowPreset window,
  )
  onSave;

  void _onBirthDateTapped(BuildContext context, DateTime? initial) {
    final bloc = context.read<CreateSynastryProfileBloc>();
    if (initial == null) {
      bloc.add(CreateSynastryProfileEvent.birthDateChanged(DateTime(2000)));
    }

    AppBottomSheet.showWithWrapper(
      context: context,
      factor: 0.5,
      builder: (context) =>
          BlocBuilder<CreateSynastryProfileBloc, CreateSynastryProfileState>(
            buildWhen: (previous, current) =>
                previous.birthDate != current.birthDate,
            bloc: bloc,
            builder: (context, state) {
              return AppDatePickerSheet(
                initial: state.birthDate,
                onSaved: (date) {
                  bloc.add(CreateSynastryProfileEvent.birthDateChanged(date));
                },
              );
            },
          ),
    );
  }

  void _onBirthTimeTapped(BuildContext context, TimeOfDay? initial) {
    final bloc = context.read<CreateSynastryProfileBloc>();

    if (initial == null) {
      bloc.add(
        const CreateSynastryProfileEvent.birthTimeChanged(
          TimeOfDay(hour: 12, minute: 0),
        ),
      );
    }

    AppBottomSheet.showWithWrapper(
      context: context,
      factor: 0.5,
      builder: (context) =>
          BlocBuilder<CreateSynastryProfileBloc, CreateSynastryProfileState>(
            buildWhen: (previous, current) =>
                previous.birthTime != current.birthTime,
            bloc: bloc,
            builder: (context, state) {
              return AppTimePickerSheet(
                initial: state.birthTime,
                onSaved: (time) {
                  bloc.add(CreateSynastryProfileEvent.birthTimeChanged(time));
                },
              );
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final bloc = CreateSynastryProfileBloc();
        if (kDebugMode && autofillInDebug) {
          return bloc..add(const CreateSynastryProfileEvent.mockProfile());
        }

        return bloc;
      },
      child: BlocListener<SynastryWorkflowBloc, SynastryWorkflowState>(
        listenWhen: (p, c) => p.createProfileStatus != c.createProfileStatus,
        listener: (context, state) {
          // TODO: implement listener
        },
        child: BlocBuilder<CreateSynastryProfileBloc, CreateSynastryProfileState>(
          buildWhen: (previous, current) => previous != current,
          builder: (context, state) {
            final l10n = AppLocalizations.of(context)!;
            final search = context.read<AddressSearchBloc>();
            final form = context.read<CreateSynastryProfileBloc>();

            return Container(
              key: SynastryKey.profileSheet,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
                minHeight: MediaQuery.of(context).size.height * 0.5,
              ),

              child: Stack(
                children: [
                  const Positioned.fill(
                    child: IgnorePointer(child: AppDialogBg(isSynastry: true)),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 25.h, 24.w, 24.h),
                    child: Column(
                      children: [
                        //* Profile Sheet Header
                        const SynastryProfileSheetHeader(),
                        SizedBox(height: _figmaFieldGap.h),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SynastryProfileNameSection(
                                  value: state.name,
                                  onChanged: (value) => form.add(
                                    CreateSynastryProfileEvent.nameChanged(
                                      value,
                                    ),
                                  ),
                                ),
                                SizedBox(height: _figmaFieldGap.h),

                                //* Profile Sheet Gender Section
                                SynastryProfileGenderSection(
                                  gender: state.gender,
                                  orientation: state.orientation,
                                  onGenderSelected: (value) => form.add(
                                    CreateSynastryProfileEvent.genderChanged(
                                      value,
                                    ),
                                  ),
                                  onOrientationSelected: (value) => form.add(
                                    CreateSynastryProfileEvent.orientationChanged(
                                      value,
                                    ),
                                  ),
                                ),
                                SizedBox(height: _figmaFieldGap.h),

                                //* Profile Sheet Birth Date Section
                                SynastryProfileBirthDateSection(
                                  value: state.birthDate,
                                  onTap: () => _onBirthDateTapped(
                                    context,
                                    state.birthDate,
                                  ),
                                ),
                                SizedBox(height: _figmaFieldGap.h),
                                //* Profile Sheet Birth Date Section
                                SynastryProfileBirthTimeSection(
                                  value: state.birthTime,
                                  onTap: () => _onBirthTimeTapped(
                                    context,
                                    state.birthTime,
                                  ),
                                ),
                                SizedBox(height: _figmaFieldGap.h),
                                //* Profile Sheet Birth Place Section
                                SynastryProfileBirthPlaceSection(
                                  search: search,
                                  query: state.birthCityQuery,
                                  onQueryChanged: (value) => form.add(
                                    CreateSynastryProfileEvent.cityChanged(
                                      value,
                                    ),
                                  ),
                                  onPlaceSelected: (place) => form.add(
                                    CreateSynastryProfileEvent.placeSelected(
                                      place,
                                    ),
                                  ),
                                ),
                                SizedBox(height: _figmaFieldGap.h),
                                //* Profile Sheet Window Section
                                SynastryProfileWindowSection(
                                  value: state.window,
                                  onChanged: (value) => form.add(
                                    CreateSynastryProfileEvent.windowChanged(
                                      value,
                                    ),
                                  ),
                                ),
                                SizedBox(height: _figmaFieldGap.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: AppButton(
                                        label: l10n
                                            .rectificationApplySheetBackButton,
                                        variant: .secondary,
                                        textColor: context
                                            .appColors
                                            .text
                                            .darkBlue
                                            .primary,
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                      ),
                                    ),
                                    8.horizontalSpace,
                                    Expanded(
                                      child: AppButton(
                                        label: l10n.synastryViewLabel,
                                        buttonKey: SynastryKey.saveProfile,
                                        enabled: state.canSave,
                                        onPressed: state.canSave
                                            ? () {
                                                // The form has no mode of its
                                                // own; supply the tab's
                                                // current astrology mode, the
                                                // same one used to send the
                                                // reading right after.
                                                final input = state.toInput(
                                                  mode: context
                                                      .read<
                                                        SynastryWorkflowBloc
                                                      >()
                                                      .state
                                                      .astrologyMode,
                                                );
                                                if (input != null) {
                                                  onSave(
                                                    input,
                                                    state.intent,
                                                    state.window,
                                                  );
                                                }
                                              }
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
