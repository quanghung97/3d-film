import 'package:flutter/material.dart';

abstract final class LoginKey {
  static const captureBoundary = ValueKey<String>('login.captureBoundary');
  static const welcomeSubtitle = ValueKey<String>('login.welcomeSubtitle');
  static const appleButton = ValueKey<String>('login.appleButton');
  static const googleButton = ValueKey<String>('login.googleButton');
  static const facebookButton = ValueKey<String>('login.facebookButton');
  static const welcomeTitle = ValueKey<String>('login.welcomeTitle');
  static const content = ValueKey<String>('login.content');
  static const welcomeHero = ValueKey<String>('login.welcomeHero');
  static const reactivationDialog = ValueKey<String>(
    'login.reactivationDialog',
  );
  static const reactivationTitle = ValueKey<String>('login.reactivationTitle');
  static const reactivationTitleViewport = ValueKey<String>(
    'login.reactivationTitleViewport',
  );
  static const reactivationDescription = ValueKey<String>(
    'login.reactivationDescription',
  );
  static const reactivateAccount = ValueKey<String>('login.reactivateAccount');
  static const keepDeletion = ValueKey<String>('login.keepDeletion');

  /// Debug-only entry to the design-system gallery.
  static const componentAuditButton = ValueKey<String>(
    'login.componentAuditButton',
  );
}
