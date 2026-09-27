import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/failures/app_failure_display.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/wrapper/common_bloc_listener.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';

/// Confirmation screen for restoring a previous purchase.
class RestorePurchaseConfirmScreen extends StatelessWidget {
  const RestorePurchaseConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<PaywallBloc, PaywallState>(
      listenWhen: (previous, current) => previous != current,
      listener: (context, state) => CommonBlocListener.handle(
        context: context,
        status: state.purchaseStatus,
        onSuccess: () {
          AppToast.show(message: l10n.welcomeToPro);
          Navigator.pop(context, true);
        },
        onFailure: () {
          AppToast.error(message: state.error.displayMessageOrGeneric(l10n));
        },
      ),
      child: AppScaffold(
        title: '',
        body: Column(
          children: [
            24.verticalSpace,

            Assets.images.restorePurchaseDecoration.image(height: 213.h),

            16.verticalSpace,

            Text(
              l10n.recoverCosmicAccessTitle,
              style: context.textTheme.body.text1.copyWith(
                color: context.appColors.text.base.white,
              ),
              textAlign: .center,
            ),

            16.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                l10n.recoverCosmicAccessDescription,
                style: context.textTheme.body.text4.copyWith(
                  color: context.appColors.text.base.white,
                ),
                textAlign: .center,
              ),
            ),
            const Spacer(),

            AppButton(
              label: l10n.settingsRestorePurchasesTitle,
              onPressed: () => context.read<PaywallBloc>().add(
                const PaywallEvent.restoreRequested(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
