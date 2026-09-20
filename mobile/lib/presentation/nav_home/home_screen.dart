import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_header.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_rectification_cta.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_overview.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Identifies each transit row until a real transit feed replaces the
  /// placeholder copy the design ships with.
  static const sampleTransitIds = ['moon', 'sun', 'mercury'];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) =>
          previous != current && current is AuthAuthenticated,
      builder: (context, state) {
        final user = (state as AuthAuthenticated).user;

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              HomeHeader(
                user: user,
                onNotificationTap: () =>
                    context.push<void>(Routes.notifications),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: AppSpacing.xl),
                      //* Transit Overview Section: ribbon heading and
                      //* today's transit rows.
                      const HomeTransitOverview(
                        transitIds: sampleTransitIds,
                      ),
                      //* Rectification CTA Section: the Home entry point
                      //* into Flow E.
                      SizedBox(height: AppSpacing.sm),
                      const HomeRectificationCta(),
                      SizedBox(height: AppSpacing.xl),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
