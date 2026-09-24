import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_chip.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/date_picker/app_date_picker.dart';
import 'package:lifelight/common/widgets/input/app_input.dart';
import 'package:lifelight/common/widgets/search/app_search_dropdown.dart';
import 'package:lifelight/common/widgets/search/app_search_field.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Complete partner form; address choices reuse the onboarding search BLoC.
/// Figma's F-02a sheet (`847:7973`) spaces its own way: `itemSpacing` 20
/// between field groups and 6 between a label and its control. Neither value
/// exists on `AppSpacing`'s 4/8/12/16/24 scale, so the sheet states them here
/// rather than rounding to a token that would drift down the form.
const _figmaFieldGap = 20.0;
const _figmaLabelGap = 6.0;

class SynastryProfileSheet extends StatefulWidget {
  const SynastryProfileSheet({required this.onSave, super.key});

  final void Function(CreateSynastryProfile, SynastryWindowPreset) onSave;

  @override
  State<SynastryProfileSheet> createState() => _SynastryProfileSheetState();
}

class _SynastryProfileSheetState extends State<SynastryProfileSheet> {
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _cityFocus = FocusNode();
  SynastryProfileGender? _gender;
  SynastryProfileOrientation? _orientation;
  BirthPlaceEntity? _place;
  DateTime? _birthDate;
  TimeOfDay? _birthTime;
  SynastryWindowPreset _window = SynastryWindowPreset.threeYears;

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _cityFocus.dispose();
    super.dispose();
  }

  bool get _canSave =>
      _nameController.text.trim().isNotEmpty &&
      _gender != null &&
      _birthDate != null &&
      _birthTime != null &&
      _place?.timezone?.isNotEmpty == true;

  void _save() {
    if (!_canSave) return;
    final place = _place!;
    widget.onSave(
      CreateSynastryProfile(
        name: _nameController.text.trim(),
        birthDate: _birthDate!.toYYYYMMDD(),
        birthTime: _birthTime!.toHHMMSS(),
        birthCity: place.city?.trim().isNotEmpty == true
            ? place.city!.trim()
            : place.displayName,
        timezone: place.timezone!,
        latitude: place.latitude,
        longitude: place.longitude,
        gender: _gender!,
        sexualOrientation: _gender == SynastryProfileGender.other
            ? _orientation
            : null,
      ),
      _window,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final search = context.read<AddressSearchBloc>();

    return SafeArea(
      child: FractionallySizedBox(
        key: SynastryKey.profileSheet,
        heightFactor: .93,
        child: Stack(
          children: [
            const Positioned.fill(
              child: IgnorePointer(child: AppDialogBg(isSynastry: true)),
            ),
            Positioned.fill(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(24.w, 25.h, 24.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.synastrySheetTitle,
                      style: typography.title.medium.copyWith(
                        color: colors.text.onPrimary,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.synastrySheetSubtitle,
                      style: typography.body.text5Intrinsic128.copyWith(
                        color: colors.text.muted,
                      ),
                    ),
                    SizedBox(height: _figmaFieldGap.h),
                    Text(
                      l10n.onboardingYourName,
                      style: typography.body.compact.copyWith(
                        color: colors.text.onPrimary,
                      ),
                    ),
                    SizedBox(height: _figmaLabelGap.h),
                    AppInput(
                      controller: _nameController,
                      fieldKey: SynastryKey.profileName,
                      placeholder: l10n.onboardingNamePlaceholder,
                      onChanged: (_) => setState(() {}),
                    ),
                    SizedBox(height: _figmaFieldGap.h),
                    Text(
                      l10n.onboardingGender,
                      style: typography.body.compact.copyWith(
                        color: colors.text.onPrimary,
                      ),
                    ),
                    SizedBox(height: _figmaLabelGap.h),
                    Wrap(
                      spacing: 8.w,
                      children: [
                        for (final gender in SynastryProfileGender.values)
                          KeyedSubtree(
                            key: SynastryKey.intent(gender.name),
                            child: AppChip(
                              label: switch (gender) {
                                SynastryProfileGender.male =>
                                  l10n.onboardingGenderMale,
                                SynastryProfileGender.female =>
                                  l10n.onboardingGenderFemale,
                                SynastryProfileGender.other =>
                                  l10n.onboardingGenderOther,
                              },
                              selected: gender == _gender,
                              onTap: () => setState(() {
                                _gender = gender;
                                if (gender != SynastryProfileGender.other) {
                                  _orientation = null;
                                }
                              }),
                            ),
                          ),
                      ],
                    ),
                    if (_gender == SynastryProfileGender.other) ...[
                      SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.onboardingSexualOrientation,
                        style: typography.body.compact.copyWith(
                          color: colors.text.onPrimary,
                        ),
                      ),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: [
                          for (final option
                              in SynastryProfileOrientation.values)
                            AppChip(
                              label: option.name,
                              selected: _orientation == option,
                              onTap: () =>
                                  setState(() => _orientation = option),
                            ),
                        ],
                      ),
                    ],
                    SizedBox(height: _figmaFieldGap.h),
                    Text(
                      l10n.synastryBirthDateLabel,
                      style: typography.body.compact.copyWith(
                        color: colors.text.onPrimary,
                      ),
                    ),
                    SizedBox(height: _figmaLabelGap.h),
                    AppInput(
                      type: AppInputType.calendar,
                      fieldKey: SynastryKey.profileBirthDate,
                      readOnly: true,
                      initialValue: _birthDate?.toYYYYMMDD() ?? '',
                      placeholder: l10n.synastryBirthDateHint,
                      onTap: () =>
                          setState(() => _birthDate ??= DateTime(2000)),
                    ),
                    if (_birthDate != null)
                      AppDatePicker(
                        initialDate: _birthDate,
                        lastDate: DateTime.now(),
                        onChanged: (date) => setState(() => _birthDate = date),
                      ),
                    SizedBox(height: _figmaFieldGap.h),
                    Text(
                      l10n.synastryBirthTimeLabel,
                      style: typography.body.compact.copyWith(
                        color: colors.text.onPrimary,
                      ),
                    ),
                    SizedBox(height: _figmaLabelGap.h),
                    AppInput(
                      type: AppInputType.time,
                      fieldKey: SynastryKey.profileBirthTime,
                      readOnly: true,
                      initialValue: _birthTime?.toHHMMSS() ?? '',
                      placeholder: l10n.synastryBirthTimeHint,
                      onTap: () => setState(
                        () =>
                            _birthTime ??= const TimeOfDay(hour: 12, minute: 0),
                      ),
                    ),
                    if (_birthTime != null)
                      AppTimePicker(
                        initialTime: _birthTime!,
                        onChanged: (time) => setState(() => _birthTime = time),
                      ),
                    SizedBox(height: _figmaFieldGap.h),
                    Text(
                      l10n.onboardingAddressCityLabel,
                      style: typography.body.compact.copyWith(
                        color: colors.text.onPrimary,
                      ),
                    ),
                    SizedBox(height: _figmaLabelGap.h),
                    BlocBuilder<AddressSearchBloc, AddressSearchState>(
                      builder: (context, searchState) => AppSearchField(
                        controller: _cityController,
                        focusNode: _cityFocus,
                        fieldKey: SynastryKey.profileBirthCity,
                        hintText: l10n.onboardingAddressSearchHint,
                        onChanged: (value) {
                          setState(() => _place = null);
                          search.add(AddressSearchEvent.queryChanged(value));
                        },
                        showDropdown:
                            _cityController.text.trim().length >= 2 &&
                            searchState.status != AddressSearchStatus.idle &&
                            searchState.query == _cityController.text,
                        dropdownBuilder: (close) => AppSearchDropdown(
                          dropdownKey: SynastryKey.addressResults,
                          statusChild: switch (searchState.status) {
                            AddressSearchStatus.loading =>
                              const AppSearchDropdownLoading(),
                            AddressSearchStatus.empty =>
                              AppSearchDropdownMessage(
                                message: l10n.onboardingAddressSearchEmpty,
                              ),
                            AddressSearchStatus.failure =>
                              AppSearchDropdownMessage(
                                message: l10n.onboardingAddressSearchError,
                              ),
                            AddressSearchStatus.idle => const SizedBox.shrink(),
                            AddressSearchStatus.success => ConstrainedBox(
                              constraints: BoxConstraints(maxHeight: 180.h),
                              child: ListView.builder(
                                shrinkWrap: true,
                                itemCount: searchState.results.length,
                                itemBuilder: (context, index) {
                                  final place = searchState.results[index];
                                  return InkWell(
                                    key: SynastryKey.addressResult(
                                      place.placeId,
                                    ),
                                    onTap: () {
                                      close();
                                      _cityController.text = place.displayName;
                                      _cityFocus.unfocus();
                                      search.add(
                                        const AddressSearchEvent.cleared(),
                                      );
                                      setState(() => _place = place);
                                    },
                                    child: Padding(
                                      padding: EdgeInsets.all(AppSpacing.md),
                                      child: Text(place.displayName),
                                    ),
                                  );
                                },
                              ),
                            ),
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: _figmaFieldGap.h),
                    Text(
                      l10n.synastryWindowLabel,
                      style: typography.body.compact.copyWith(
                        color: colors.text.onPrimary,
                      ),
                    ),
                    SizedBox(height: _figmaLabelGap.h),
                    DropdownButton<SynastryWindowPreset>(
                      key: SynastryKey.profileRange,
                      isExpanded: true,
                      value: _window,
                      items: [
                        for (final value in SynastryWindowPreset.values)
                          DropdownMenuItem(
                            key: value == SynastryWindowPreset.sevenYears
                                ? SynastryKey.rangeDropdown
                                : null,
                            value: value,
                            child: Text(switch (value) {
                              SynastryWindowPreset.oneYear =>
                                l10n.synastryWindowOneYear,
                              SynastryWindowPreset.threeYears =>
                                l10n.synastryWindowThreeYears,
                              SynastryWindowPreset.sevenYears =>
                                l10n.synastryWindowSevenYears,
                            }),
                          ),
                      ],
                      onChanged: (value) =>
                          setState(() => _window = value ?? _window),
                    ),
                    SizedBox(height: _figmaFieldGap.h),
                    AppButton(
                      label: l10n.synastrySaveProfile,
                      buttonKey: SynastryKey.saveProfile,
                      enabled: _canSave,
                      onPressed: _canSave ? _save : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
