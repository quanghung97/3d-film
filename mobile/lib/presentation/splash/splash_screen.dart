import 'package:flutter/material.dart';
import 'package:mobile/common/widgets/app_loading.dart';
import 'package:mobile/core/theme/app_colors.dart';

/// Cold-start placeholder shown while `AuthBloc` resolves the stored
/// session.
///
/// The router redirects away from here as soon as auth state settles, so
/// this only ever shows for the brief startup window.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: AppLoading(),
    );
  }
}
