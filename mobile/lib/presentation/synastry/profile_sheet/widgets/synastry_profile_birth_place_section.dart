import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/search/app_search_dropdown.dart';
import 'package:lifelight/common/widgets/search/app_search_field.dart';
import 'package:lifelight/common/widgets/text_gradient.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/widgets/synastry_profile_sheet_field.dart';

/// City search input and the address result dropdown.
class SynastryProfileBirthPlaceSection extends StatelessWidget {
  const SynastryProfileBirthPlaceSection({
    required this.search,
    required this.query,
    required this.onQueryChanged,
    required this.onPlaceSelected,
    super.key,
  });

  final AddressSearchBloc search;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<BirthPlaceEntity> onPlaceSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SynastryProfileSheetField(
      label: l10n.onboardingAddressCityLabel,
      child: BlocConsumer<AddressSearchBloc, AddressSearchState>(
        bloc: search,
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.query != current.query ||
            previous.results != current.results,
        listener: (context, state) {
          if (state.status != AddressSearchStatus.success ||
              state.query != query) {
            return;
          }
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted ||
                search.state.status != AddressSearchStatus.success ||
                search.state.query != query) {
              return;
            }
            Scrollable.ensureVisible(
              context,
              alignment: 1,
              alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
            );
          });
        },
        builder: (context, searchState) => LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final showResults =
                searchState.status == AddressSearchStatus.success &&
                searchState.query == query &&
                query.trim().length >= 2;
            final position = Scrollable.maybeOf(context)?.position;
            final viewportHeight =
                position != null && position.hasViewportDimension
                ? position.viewportDimension
                : MediaQuery.sizeOf(context).height -
                      MediaQuery.viewInsetsOf(context).bottom;
            final resultsHeight = min(
              min(searchState.results.length * 47.h + 1.h, 4 * 47.h + 1.h),
              max(0.0, viewportHeight - 54.h),
            );

            return Column(
              children: [
                AppSearchField(
                  initialValue: query,
                  fieldKey: SynastryKey.profileBirthCity,
                  hintText: l10n.onboardingAddressSearchHint,
                  style: context.textTheme.body.text4,
                  onChanged: (value) {
                    onQueryChanged(value);
                    search.add(AddressSearchEvent.queryChanged(value));
                  },
                  showDropdown:
                      query.trim().length >= 2 &&
                      searchState.status != AddressSearchStatus.idle &&
                      searchState.query == query,
                  dropdownWidth: width,
                  dropdownBuilder: (close) => AppSearchDropdown(
                    dropdownKey: SynastryKey.addressResults,

                    statusChild: switch (searchState.status) {
                      AddressSearchStatus.loading =>
                        const AppSearchDropdownLoading(),
                      AddressSearchStatus.empty => AppSearchDropdownMessage(
                        message: l10n.onboardingAddressSearchEmpty,
                      ),
                      AddressSearchStatus.failure => AppSearchDropdownMessage(
                        message: l10n.onboardingAddressSearchError,
                      ),
                      AddressSearchStatus.idle => const SizedBox.shrink(),
                      //* Address Results Section: Select a matching birth city.
                      AddressSearchStatus.success => SizedBox(
                        height: resultsHeight,
                        child: ListView.separated(
                          key: SynastryKey.addressResultList,
                          primary: false,
                          shrinkWrap: true,
                          itemCount: searchState.results.length,
                          padding: EdgeInsets.all(1.r),
                          separatorBuilder: (_, _) => SizedBox(height: 1.h),
                          itemBuilder: (context, index) {
                            final place = searchState.results[index];
                            final highlighted = index == 0;
                            return Material(
                              color: highlighted
                                  ? context.appColors.surface.frame
                                  : Colors.white.withValues(alpha: 10 / 255),
                              borderRadius: highlighted
                                  ? BorderRadius.vertical(
                                      top: Radius.circular(AppRadius.xs),
                                    )
                                  : BorderRadius.zero,
                              child: InkWell(
                                key: SynastryKey.addressResult(place.placeId),
                                onTap: () {
                                  close();
                                  onPlaceSelected(place);
                                  search.add(
                                    const AddressSearchEvent.cleared(),
                                  );
                                },
                                child: Padding(
                                  padding: EdgeInsets.all(14.r),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          place.displayName,
                                          key: SynastryKey.addressResultLabel(
                                            place.placeId,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: context
                                              .textTheme
                                              .body
                                              .text4Intrinsic
                                              .copyWith(
                                                color: highlighted
                                                    ? context
                                                          .appColors
                                                          .text
                                                          .darkBlue
                                                          .primary
                                                    : context
                                                          .appColors
                                                          .text
                                                          .muted,
                                              ),
                                        ),
                                      ),
                                      if (highlighted) ...[
                                        SizedBox(width: 8.w),
                                        TextGradient(
                                          gradient: AppGradients.primaryBorder,
                                          child: Text(
                                            l10n.onboardingAddressSelect,
                                            key:
                                                SynastryKey.addressResultSelect(
                                                  place.placeId,
                                                ),
                                            style: context.textTheme.body.text5,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    },
                  ),
                ),
                // Reserve the overlay's height so the form can scroll it into view.
                if (showResults) SizedBox(height: 8.h + resultsHeight),
              ],
            );
          },
        ),
      ),
    );
  }
}
