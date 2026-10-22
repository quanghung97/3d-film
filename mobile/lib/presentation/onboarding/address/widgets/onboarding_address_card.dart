import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/search/app_search_field.dart';
import 'package:lifelight/common/widgets/text_gradient.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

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
    final typography = AppTypography.of(context);

    return SizedBox(
      key: OnboardingKey.addressCard,
      width: double.infinity,
      height: 343.h,
      child: Stack(
        children: [
          const Positioned.fill(child: AppDialogBg()),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(
                top: 32.h,
                left: 24.w,
                right: 24.w,
                bottom: 24.h,
              ),
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, child) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    //* Address Label Section: Identifies the birthplace field.
                    Text(
                      l10n.onboardingAddressCityLabel,
                      key: OnboardingKey.addressLabel,
                      style: typography.body.compact.semibold.copyWith(
                        color: context.appColors.text.onPrimary,
                        fontSize: 12.sp,
                        height: 16 / 12,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    //* Address Search Section: Captures the city query.
                    AppSearchField(
                      controller: controller,
                      focusNode: focusNode,
                      fieldKey: OnboardingKey.addressSearchField,
                      hintText: l10n.onboardingAddressSearchHint,
                      onChanged: onQueryChanged,
                    ),
                    if (value.text.trim().length >= 2 &&
                        searchState.status != AddressSearchStatus.idle &&
                        searchState.query == value.text) ...[
                      SizedBox(height: 8.h),
                      Expanded(child: _buildSearchContent(context)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchContent(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final messageStyle = AppTypography.of(
      context,
    ).body.compact.copyWith(color: context.appColors.text.primary);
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
      color: Colors.white.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(AppRadius.xs),
      border: Border.all(
        color: context.appColors.text.primary.withValues(alpha: 0.15),
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: ListView.separated(
      key: OnboardingKey.addressResultsList,
      primary: false,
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
        ? context.appColors.surface.frame
        : Colors.white.withValues(alpha: 10 / 255),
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
                        ? context.appColors.text.darkBlue.primary
                        : context.appColors.text.muted,
                  ),
                ),
              ),
              if (highlighted) ...[
                SizedBox(width: 8.w),
                TextGradient(
                  gradient: AppGradients.primaryBorder,
                  child: Text(
                    selectLabel,
                    key: OnboardingKey.addressResultSelect(place.placeId),
                    style: context.textTheme.body.text5,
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
