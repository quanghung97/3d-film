import 'package:flutter/foundation.dart';

/// Stable selectors for the Synastry tab, profile form and letters.
abstract final class SynastryKey {
  static const screen = ValueKey<String>('synastry.screen');
  static const loading = ValueKey<String>('synastry.loading');
  static const emptyProfiles = ValueKey<String>('synastry.emptyProfiles');
  static const addProfile = ValueKey<String>('synastry.addProfile');
  static const submit = ValueKey<String>('synastry.submit');
  static const pending = ValueKey<String>('synastry.pending');
  static const error = ValueKey<String>('synastry.error');
  static const rangeDropdown = ValueKey<String>('synastry.rangeDropdown');
  static const profileSheet = ValueKey<String>('synastry.profileSheet');
  static const profileName = ValueKey<String>('synastry.profileName');
  static const profileBirthDate = ValueKey<String>('synastry.profileBirthDate');
  static const profileBirthTime = ValueKey<String>('synastry.profileBirthTime');
  static const profileBirthCity = ValueKey<String>('synastry.profileBirthCity');
  static const profileRange = ValueKey<String>('synastry.profileRange');
  static const saveProfile = ValueKey<String>('synastry.saveProfile');
  static const addressResults = ValueKey<String>('synastry.addressResults');
  static const lettersButton = ValueKey<String>('synastry.lettersButton');
  static const letters = ValueKey<String>('synastry.letters');
  static const lettersList = ValueKey<String>('synastry.lettersList');
  static const lettersEmpty = ValueKey<String>('synastry.lettersEmpty');
  static const lettersLoading = ValueKey<String>('synastry.lettersLoading');

  static ValueKey<String> profile(String id) =>
      ValueKey<String>('synastry.profile.$id');
  static ValueKey<String> intent(String id) =>
      ValueKey<String>('synastry.intent.$id');
  static ValueKey<String> addressResult(int id) =>
      ValueKey<String>('synastry.addressResult.$id');
  static ValueKey<String> letter(String id) =>
      ValueKey<String>('synastry.letter.$id');
  static ValueKey<String> openLetter(String id) =>
      ValueKey<String>('synastry.openLetter.$id');
  static ValueKey<String> result(String id) =>
      ValueKey<String>('synastry.result.$id');
}
