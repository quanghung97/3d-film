import 'package:astara/domain/onboarding/entities/onboarding_signature.dart';

/// Read-only access to the authenticated account's saved first reading.
abstract interface class IFirstGlimpseRepository {
  Future<List<OnboardingSignature>> getSignatures();
}
