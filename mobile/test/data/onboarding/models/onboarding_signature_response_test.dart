import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/auth/models/responses/auth_session_response.dart';
import 'package:lifelight/data/onboarding/models/responses/onboarding_signature_response.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_signature.dart';

void main() {
  final longInsight =
      '## Heading\n\n**Strengths**\n- one\n- two\n\n**Challenges**\n- a\n'
      '${'x' * 3000}\n';
  final question = 'q' * 500;

  test('parses a signature preserving long markdown and question', () {
    final response = OnboardingSignatureResponse.fromJson({
      'id': 'sig-1',
      'kind': 'sun',
      'evidence': {'a': 1},
      'insight': longInsight,
      'question': question,
    });

    expect(
      response.toEntity(),
      OnboardingSignature(
        id: 'sig-1',
        insight: longInsight,
        question: question,
      ),
    );
  });

  test('session carries signatures and defaults to empty when absent', () {
    Map<String, dynamic> session() => {
      'access_token': 'a',
      'refresh_token': 'r',
      'token_type': 'Bearer',
      'expires_in': 3600,
      'user': {
        'user_id': 'user-1',
        'is_new_user': false,
        'has_completed_onboarding': true,
        'language': 'en',
      },
      'entitlement': {
        'plan': 'free',
        'preferred_interpretation_style': 'digital_soulmate',
        'preferred_interpretation_length': 'brief',
        'aha_consumed': false,
      },
    };

    expect(AuthSessionResponse.fromJson(session()).signatures, isEmpty);
    expect(
      AuthSessionResponse.fromJson({...session(), 'signatures': []}).signatures,
      isEmpty,
    );
    final withSignature = AuthSessionResponse.fromJson({
      ...session(),
      'signatures': [
        {
          'id': 's',
          'kind': 'k',
          'evidence': {},
          'insight': 'i',
          'question': 'q',
        },
      ],
    });
    expect(withSignature.signatures.single.id, 's');
    expect(withSignature.toString(), isNot(contains('<redacted>x')));
  });
}
