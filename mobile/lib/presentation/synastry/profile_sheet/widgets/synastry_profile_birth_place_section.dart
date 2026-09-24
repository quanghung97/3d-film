import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/search/app_search_dropdown.dart';
import 'package:lifelight/common/widgets/search/app_search_field.dart';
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
      child: BlocBuilder<AddressSearchBloc, AddressSearchState>(
        bloc: search,
        builder: (context, searchState) => LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            return AppSearchField(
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
                  AddressSearchStatus.success => Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    height: max(40.h, searchState.results.length * 40.h) + 32.h,
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: searchState.results.length,
                      padding: EdgeInsets.all(16.r),
                      itemBuilder: (context, index) {
                        final place = searchState.results[index];
                        return InkWell(
                          key: SynastryKey.addressResult(place.placeId),
                          onTap: () {
                            close();
                            onPlaceSelected(place);
                            search.add(const AddressSearchEvent.cleared());
                          },
                          child: Container(
                            height: 40.h,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              place.displayName,
                              style: context.textTheme.body.text4,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
