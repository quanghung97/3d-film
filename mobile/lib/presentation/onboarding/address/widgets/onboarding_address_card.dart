import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/search/app_search_dropdown.dart';
import 'package:lifelight/common/widgets/search/app_search_field.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

/// Displays the notched birthplace card and its anchored search suggestions.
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
  final void Function(BirthPlaceEntity place, VoidCallback closeDropdown)
  onBirthPlaceSelected;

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
              padding: EdgeInsets.only(top: 32.h, left: 24.w, right: 24.w),
              child: Column(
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
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, child) => AppSearchField(
                      controller: controller,
                      focusNode: focusNode,
                      fieldKey: OnboardingKey.addressSearchField,
                      hintText: l10n.onboardingAddressSearchHint,
                      onChanged: onQueryChanged,
                      showDropdown:
                          value.text.trim().length >= 2 &&
                          searchState.status != AddressSearchStatus.idle &&
                          searchState.query == controller.text,
                      dropdownWidth: 310.w,
                      dropdownBuilder: (closeDropdown) =>
                          _buildDropdown(context, closeDropdown),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(BuildContext context, VoidCallback closeDropdown) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: 310.w,
      child: AppSearchDropdown(
        dropdownKey: searchState.status == AddressSearchStatus.success
            ? OnboardingKey.addressResults
            : null,
        statusChild: switch (searchState.status) {
          AddressSearchStatus.loading => const AppSearchDropdownLoading(
            loadingKey: OnboardingKey.addressSearchLoading,
          ),
          AddressSearchStatus.empty => AppSearchDropdownMessage(
            message: l10n.onboardingAddressSearchEmpty,
            messageKey: OnboardingKey.addressSearchEmpty,
          ),
          AddressSearchStatus.failure => AppSearchDropdownMessage(
            message: l10n.onboardingAddressSearchError,
            messageKey: OnboardingKey.addressSearchError,
          ),
          AddressSearchStatus.success => _buildResults(context, closeDropdown),
          AddressSearchStatus.idle => const SizedBox.shrink(),
        },
      ),
    );
  }

  Widget _buildResults(BuildContext context, VoidCallback closeDropdown) =>
      ConstrainedBox(
        constraints: BoxConstraints(maxHeight: 189.h),
        child: Scrollable(
          key: OnboardingKey.addressResultsList,
          viewportBuilder: (context, offset) => ShrinkWrappingViewport(
            offset: offset,
            slivers: [
              SliverList.separated(
                itemCount: searchState.results.length,
                itemBuilder: (context, index) => _AddressResultRow(
                  key: OnboardingKey.addressResult(
                    searchState.results[index].placeId,
                  ),
                  place: searchState.results[index],
                  selected: index == 0,
                  selectLabel: index == 0
                      ? AppLocalizations.of(context)!
                            .onboardingAddressSelect
                      : null,
                  onTap: () => onBirthPlaceSelected(
                    searchState.results[index],
                    closeDropdown,
                  ),
                ),
                separatorBuilder: (context, index) => const SizedBox(height: 1),
              ),
            ],
          ),
        ),
      );
}

class _AddressResultRow extends StatelessWidget {
  const _AddressResultRow({
    required this.place,
    required this.selected,
    required this.selectLabel,
    required this.onTap,
    super.key,
  });

  final BirthPlaceEntity place;
  final bool selected;
  final String? selectLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected
        ? const Color(0xFFEAE5DA)
        : Colors.white.withValues(alpha: 0.04),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.of(context).body.compact.copyWith(
                    color: selected
                        ? context.appColors.text.primary
                        : context.appColors.text.primary.withValues(
                            alpha: 0.65,
                          ),
                    fontSize: 14.sp,
                    height: 20 / 14,
                  ),
                ),
              ),
              if (selectLabel != null) ...[
                SizedBox(width: 8.w),
                Text(
                  selectLabel!,
                  style: AppTypography.of(context).body.compact.semibold
                      .copyWith(
                        color: const Color(0xFFB47745),
                        fontSize: 14.sp,
                        height: 20 / 14,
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
