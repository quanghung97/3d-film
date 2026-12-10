import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/search/app_search_field.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/onboarding/entities/birth_place_entity.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

/// Displays the birthplace card with scrollable suggestions below the field.
class OnboardingAddressCard extends StatelessWidget {
  const OnboardingAddressCard({
    required this.controller,
    required this.focusNode,
    required this.searchState,
    required this.onQueryChanged,
    required this.onBirthPlaceSelected,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final AddressSearchState searchState;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<BirthPlaceEntity> onBirthPlaceSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ScreenUtilPlus.of(context);
    return SizedBox(
      key: OnboardingKey.addressCard,
      width: double.infinity,
      height: 247.h,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, child) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            //* Address Search Section: Captures the city query.
            AppSearchField(
              onDarkSurface: true,
              controller: controller,
              focusNode: focusNode,
              fieldKey: OnboardingKey.addressSearchField,
              hintText: l10n.onboardingAddressSearchHint,
              onChanged: onQueryChanged,
            ),
            if (value.text.trim().length >= 2 &&
                searchState.status != AddressSearchStatus.idle &&
                searchState.query == value.text) ...[
              SizedBox(height: 12.h),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: _buildSearchContent(context),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSearchContent(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final messageStyle = AppTypography.of(
      context,
    ).body.compact.copyWith(color: context.appColors.text.onOverlay);
    return switch (searchState.status) {
      AddressSearchStatus.loading => Padding(
        padding: EdgeInsets.only(top: 16.h),
        child: const Align(
          alignment: Alignment.topCenter,
          child: CircularProgressIndicator(
            key: OnboardingKey.addressSearchLoading,
            strokeWidth: 2,
          ),
        ),
      ),
      AddressSearchStatus.empty => Text(
        l10n.onboardingAddressSearchEmpty,
        key: OnboardingKey.addressSearchEmpty,
        textAlign: TextAlign.center,
        style: messageStyle,
      ),
      AddressSearchStatus.failure => Text(
        l10n.onboardingAddressSearchError,
        key: OnboardingKey.addressSearchError,
        textAlign: TextAlign.center,
        style: messageStyle,
      ),
      AddressSearchStatus.success => _buildResults(context),
      AddressSearchStatus.idle => const SizedBox.shrink(),
    };
  }

  Widget _buildResults(BuildContext context) => Container(
    key: OnboardingKey.addressResults,
    decoration: BoxDecoration(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.xs),
      border: Border.all(color: context.appColors.border.faint),
    ),
    clipBehavior: Clip.antiAlias,
    child: ListView.separated(
      key: OnboardingKey.addressResultsList,
      primary: false,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: searchState.results.length,
      itemBuilder: (context, index) => _AddressResultRow(
        key: OnboardingKey.addressResult(searchState.results[index].placeId),
        place: searchState.results[index],
        highlighted: index == 0,
        selectLabel: AppLocalizations.of(context)!.onboardingAddressSelect,
        onTap: () => onBirthPlaceSelected(searchState.results[index]),
      ),
      separatorBuilder: (context, index) => const SizedBox(height: 1),
    ),
  );
}

class _AddressResultRow extends StatelessWidget {
  const _AddressResultRow({
    required this.place,
    required this.highlighted,
    required this.selectLabel,
    required this.onTap,
    super.key,
  });

  final BirthPlaceEntity place;
  final bool highlighted;
  final String selectLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: highlighted
        ? AppColors.onboardingSelectedFill
        : context.appColors.bg.unactive.withValues(alpha: 0.1),
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 46.h,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  place.displayName,
                  key: OnboardingKey.addressResultLabel(place.placeId),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.body.text4Intrinsic.copyWith(
                    color: highlighted
                        ? context.appColors.text.onOverlay
                        : context.appColors.text.onOverlaySecondary,
                  ),
                ),
              ),
              if (highlighted) ...[
                SizedBox(width: 8.w),
                Text(
                  selectLabel,
                  key: OnboardingKey.addressResultSelect(place.placeId),
                  style: context.textTheme.body.text5Intrinsic.copyWith(
                    color: context.appColors.text.onOverlay,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
