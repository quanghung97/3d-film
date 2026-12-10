import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_checkpoint_page.dart';
import 'package:astara/presentation/onboarding/shared/widgets/onboarding_step_header.dart';

class OnboardingProfileHeader extends StatelessWidget {
  const OnboardingProfileHeader({
    required this.step,
    required this.totalSteps,
    required this.title,
    this.showTitle = true,
    super.key,
  });

  final int step;
  final int totalSteps;
  final String title;
  final bool showTitle;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<OnboardingBloc, OnboardingState>(
        buildWhen: (previous, current) =>
            previous.currentUser != current.currentUser ||
            previous.currentPage != current.currentPage,
        builder: (context, state) => OnboardingStepHeader(
          step: step,
          totalSteps: totalSteps,
          title: title,
          showTitle: showTitle,
          completedSegments: OnboardingCheckpointPage.completedSegmentIndexes(
            state.currentUser,
          ),
          onSegmentTap: (index) {
            final pageIndex = OnboardingCheckpointPage.pageIndexForSemanticStep(
              index + 1,
            );
            if (pageIndex != null) {
              context.read<OnboardingBloc>().add(
                OnboardingEvent.pageChanged(pageIndex),
              );
            }
          },
        ),
      );
}
