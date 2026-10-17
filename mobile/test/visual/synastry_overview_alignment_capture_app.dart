// Controlled Synastry overview fixture: production widgets, no network.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_overview_card.dart';

import '../presentation/synastry/support/synastry_auth_bloc.dart';

void main() => runApp(
  ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (_, _) => BlocProvider<AuthBloc>(
      create: (_) => SynastryAuthBloc(
        user: const UserEntity(
          id: 'synastry-capture-user',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'vi',
          plan: PaymentPlan.pro,
        ),
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.western,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            backgroundColor: context.appColors.bg.scaffold,
            body: const SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: SynastryReadingOverviewCard(
                  lagnaComparison: SynastryLagnaComparison(
                    signA: ZodiacSign.leo,
                    signB: ZodiacSign.scorpio,
                    sameSign: false,
                    lordRelationship: SynastryLordRelationship.friend,
                  ),
                  partnerName: 'An',
                  mode: AstrologyMode.western,
                  resultText:
                      '**Nhịp điệu chung**\n\n'
                      'Hai bạn có thể xây dựng sự tin cậy bằng cách nói rõ '
                      'mong muốn và lắng nghe với *sự quan tâm*.\n\n'
                      'Dành thời gian cho nhau.\n\n'
                      '- Chia sẻ điều bạn cần.\n'
                      '- Đáp lại bằng hành động nhỏ, đều đặn.\n\n'
                      '**Khoảng riêng để lớn lên**\n\n'
                      'Tôn trọng sự khác biệt giúp hai bạn hiểu nhau hơn, '
                      'thay vì vội đưa ra cùng một câu trả lời.',
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);
