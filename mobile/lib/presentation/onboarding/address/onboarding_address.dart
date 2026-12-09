import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/domain/onboarding/entities/birth_place_entity.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/address/widgets/onboarding_address_card.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/onboarding/profile/widgets/onboarding_profile_header.dart';

/// Composes the third onboarding step for collecting a birthplace.
class OnboardingAddress extends StatefulWidget {
  const OnboardingAddress({
    required this.step,
    required this.totalSteps,
    required this.onBirthPlaceSelected,
    this.selectedBirthPlace,
    this.initialBirthCity,
    super.key,
  });

  /// One-based step number shown in the progress header.
  final int step;

  /// Total number of onboarding steps.
  final int totalSteps;

  /// Existing selection restored from the owning onboarding BLoC.
  final BirthPlaceEntity? selectedBirthPlace;

  /// Canonical saved city when the server snapshot has no geocoder identity.
  final String? initialBirthCity;

  /// Persists a place after the user selects a suggestion.
  final ValueChanged<BirthPlaceEntity> onBirthPlaceSelected;

  @override
  State<OnboardingAddress> createState() => _OnboardingAddressState();
}

class _OnboardingAddressState extends State<OnboardingAddress> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late final AddressSearchBloc _searchBloc;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.selectedBirthPlace?.displayName ?? widget.initialBirthCity,
    );
    _focusNode = FocusNode();
    _searchBloc = context.read<AddressSearchBloc>();
  }

  @override
  void didUpdateWidget(covariant OnboardingAddress oldWidget) {
    super.didUpdateWidget(oldWidget);
    final place = widget.selectedBirthPlace;
    if (place != null && place != oldWidget.selectedBirthPlace) {
      _controller.value = TextEditingValue(
        text: place.displayName,
        selection: TextSelection.collapsed(offset: place.displayName.length),
      );
    } else if (place == null &&
        widget.initialBirthCity != oldWidget.initialBirthCity &&
        widget.initialBirthCity != null) {
      final city = widget.initialBirthCity!;
      _controller.value = TextEditingValue(
        text: city,
        selection: TextSelection.collapsed(offset: city.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool _searchBlocBuildWhen(
    AddressSearchState previous,
    AddressSearchState current,
  ) {
    return previous.query != current.query ||
        previous.status != current.status ||
        previous.failure != current.failure ||
        !listEquals(previous.results, current.results);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        OnboardingProfileHeader(
          step: widget.step,
          totalSteps: widget.totalSteps,
          title: l10n.onboardingAddressTitle,
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: SizedBox(
                    width: double.infinity,
                    child: Align(
                      child: Transform.translate(
                        offset: Offset(0, -20.h),
                        child:
                            BlocBuilder<AddressSearchBloc, AddressSearchState>(
                              buildWhen: _searchBlocBuildWhen,
                              bloc: _searchBloc,
                              builder: (context, searchState) =>
                                  OnboardingAddressCard(
                                    controller: _controller,
                                    focusNode: _focusNode,
                                    searchState: searchState,
                                    onQueryChanged: (query) {
                                      _searchBloc.add(
                                        AddressSearchEvent.queryChanged(query),
                                      );
                                    },
                                    onBirthPlaceSelected: (place) {
                                      _controller.value = TextEditingValue(
                                        text: place.displayName,
                                        selection: TextSelection.collapsed(
                                          offset: place.displayName.length,
                                        ),
                                      );
                                      _focusNode.unfocus();
                                      _searchBloc.add(
                                        const AddressSearchEvent.cleared(),
                                      );
                                      widget.onBirthPlaceSelected(place);
                                    },
                                  ),
                            ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
