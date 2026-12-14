import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// The brand and signed-in account in the drawer (Figma 3232:112881).
class HomeSidebarHeader extends StatelessWidget {
  const HomeSidebarHeader({required this.user, super.key});

  final UserEntity? user;

  @override
  Widget build(BuildContext context) {
    final account = user;
    final avatarUrl = account?.avatarUrl?.trim();
    final avatar = avatarUrl != null && avatarUrl.isNotEmpty
        ? NetworkImage(avatarUrl)
        : null;
    final l10n = AppLocalizations.of(context)!;
    final white = context.appColors.text.base.white;
    final label = context.textTheme.body.text3Intrinsic.copyWith(color: white);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        //* Brand Lockup Section: Mark and wordmark share a bottom edge.
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            textDirection: TextDirection.ltr,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: context.w(64),
                height: context.h(196 / 3),
                // Exported on the drawer background so Figma's blends are
                // preserved; the transparent export turns the circle gold.
                child: const AssetGenImage(
                  'assets/images/film_sidebar_brand.webp',
                ).image(fit: BoxFit.contain, alignment: Alignment.centerLeft),
              ),
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: context.h(39)),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text('stara.', style: label),
                  ),
                ),
              ),
            ],
          ),
        ),
        //* Account Section: Center the avatar over the account and plan.
        DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0x0D2D3A2D))),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: context.h(16)),
            child: Column(
              children: [
                Container(
                  foregroundDecoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0x332D3A2D),
                      width: context.r(0.25),
                    ),
                  ),
                  child: CircleAvatar(
                    key: HomeKey.sidebarAvatar,
                    radius: context.r(16),
                    backgroundColor: const Color(0xFFF0EDEB),
                    backgroundImage: const AssetImage(
                      'assets/images/home_sidebar_avatar.png',
                    ),
                    foregroundImage: avatar,
                    onForegroundImageError: avatar == null ? null : (_, _) {},
                  ),
                ),
                if (account != null) ...[
                  SizedBox(height: context.h(8)),
                  if (account.email ?? account.name case final String name) ...[
                    Text(
                      name,
                      key: HomeKey.sidebarAccountEmail,
                      style: label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: context.h(4)),
                  ],
                  Text(
                    account.isPro
                        ? l10n.settingsCurrentSubscriptionProActive
                        : l10n.settingsCurrentSubscriptionFreeActive,
                    key: HomeKey.sidebarAccountPlan,
                    textAlign: TextAlign.center,
                    style: context.textTheme.body.text5Mono.copyWith(
                      color: white,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
