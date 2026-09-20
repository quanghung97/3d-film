import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/shared/utils/app_utils.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppCurrentVersion extends StatelessWidget {
  const AppCurrentVersion({super.key});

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
    final style = context.textTheme.body.text4Medium.fontNormal.copyWith(
      color: context.appColors.text.base.white,
    );

    return Center(
      child: FutureBuilder(
        future: _getAppVersion(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox.shrink();
          } else if (snapshot.hasError) {
            return Text('Geniport - v1.0.0', style: style);
          } else {
            return Text('Geniport - v${snapshot.data}', style: style);
          }
        },
      ),
    );
  }
}
