import 'package:flutter/material.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/shared/utils/app_utils.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppCurrentVersion extends StatelessWidget {
  const AppCurrentVersion({
    this.compact = false,
    this.versionTextKey,
    super.key,
  });

  final bool compact;
  final Key? versionTextKey;

  Future<String> _getAppVersion() async {
    if (AppUtils.appVersion.isNotEmpty) {
      return AppUtils.appVersion;
    }

    // Replace this with actual logic to get the app version.
    final packageInfo = await PackageInfo.fromPlatform();
    final version = '${packageInfo.version}.${packageInfo.buildNumber}';
    AppUtils.appVersion = version;
    return version;
  }

  @override
  Widget build(BuildContext context) {
    final white = context.appColors.text.base.white;
    final body = context.textTheme.body;
    final textStyle = compact
        ? body.text6.fontNormal.copyWith(color: white.withValues(alpha: 0.5))
        : body.text4Medium.fontNormal.copyWith(color: white);

    return Center(
      child: FutureBuilder(
        future: _getAppVersion(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox.shrink();
          }
          final version = snapshot.hasError ? '1.0.0' : snapshot.data;
          return Text(
            '${compact ? '' : 'Geniport - '}v$version',
            key: versionTextKey,
            style: textStyle,
          );
        },
      ),
    );
  }
}
