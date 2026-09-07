import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Context-free entry point to the generated localizations.
///
/// Resolves `AppLocalizations` from the root navigator's `BuildContext`, so
/// call sites without a local `context` (services, controllers) can read
/// strings as `l10n.appTitle`.
AppLocalizations get l10n =>
    AppLocalizations.of(rootNavigatorKey.currentContext!)!;
