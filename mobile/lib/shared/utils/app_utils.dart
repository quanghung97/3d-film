import 'package:url_launcher/url_launcher.dart';

class AppUtils {
  AppUtils._();

  String _appVersion = '';

  static final AppUtils instance = AppUtils._();

  static String get appVersion => instance._appVersion;
  
  static set appVersion(String value) => instance._appVersion = value;

  static Future<void> openUrl(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }
}
