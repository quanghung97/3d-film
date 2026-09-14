import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';
import 'package:lifelight/presentation/ask_letter_list/keys/ask_letter_list_key.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/ask_letter_card_shimmer.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/ask_letter_list_content.dart';

class AskLetterListScreen extends StatelessWidget {
  const AskLetterListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<AskLetterListBloc, AskLetterListState>(
      listenWhen: (previous, current) =>
          previous.error != current.error &&
          current.status.isFailure &&
          current.error != null,
      listener: (context, state) {
        AppToast.show(
          message: state.error!.displayError(l10n),
          type: AppToastType.error,
          messageKey: AskLetterListKey.errorMessage,
        );
      },
      child: Scaffold(
        key: AskLetterListKey.screen,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Assets.images.imageOnboardingBackground.image(fit: BoxFit.cover),
            SafeArea(
              child: Column(
                children: [
                  //* Inbox Header Section: title, subtitle, and compose affordance.
                  Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 16.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.askLetterListTitle,
                                style: context.textTheme.title.display.copyWith(
                                  color: context.appColors.text.base.white,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                l10n.askLetterListSubtitle,
                                style: context.textTheme.body.text1.copyWith(
                                  color: context
                                      .appColors
                                      .text
                                      .base
                                      .whiteSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Semantics(
                          label: l10n.askLetterListComposeSemantics,
                          button: true,
                          child: IconButton(
                            key: AskLetterListKey.composeButton,
                            onPressed: () async {
                              final submitted = await context.push<bool>(
                                Routes.askPriest,
                              );
                              if (submitted == true && context.mounted) {
                                context.read<AskLetterListBloc>().add(
                                  const AskLetterListEvent.refreshed(),
                                );
                              }
                            },
                            icon: Assets.images.askLetterCompose.image(
                              width: 48.w,
                              height: 64.h,
                              fit: BoxFit.contain,
                              excludeFromSemantics: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: BlocBuilder<AskLetterListBloc, AskLetterListState>(
                      builder: (context, state) {
                        if (state.status.isLoading && state.turns.isEmpty) {
                          return Center(
                            child: Column(
                              key: AskLetterListKey.shimmer,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const AskLetterCardShimmer(),
                                SizedBox(height: 24.h),
                                const AskLetterCardShimmer(),
                              ],
                            ),
                          );
                        }

                        if (state.turns.isNotEmpty) {
                          //* Letter Groups Section: real letters grouped by device-local date.
                          return AskLetterListContent(turns: state.turns);
                        }

                        if (state.status.isSuccess && state.turns.isEmpty) {
                          return Center(
                            child: Text(
                              l10n.askLetterListEmpty,
                              key: AskLetterListKey.emptyMessage,
                              style: context.textTheme.body.text1.copyWith(
                                color: context.appColors.text.base.white,
                              ),
                            ),
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  AppBottomNav(
                    selectedIndex: AppBottomNavDestination.ask.index,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
