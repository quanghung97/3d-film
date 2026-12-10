import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_reading_depth_options.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const approvedDepthCopy = <String, List<String>>{
  'en': ['In-Depth Reading', 'More detail and nuance'],
  'vi': ['Luận giải chuyên sâu', 'Phân tích chi tiết và sâu hơn'],
  'es': ['Lectura en profundidad', 'Más detalles y matices'],
  'fr': ['Lecture approfondie', 'Plus de détails et de nuances'],
  'zh': ['深度解读', '更深入、更细致的解读'],
  'ja': ['詳しいリーディング', 'より詳しく、深く読み解く'],
  'ko': ['심층 해석', '더 자세하고 깊이 있는 해석'],
};

const approvedLockedCopy = <String, String>{
  'en':
      'To read this compatibility letter again, renew or reactivate an eligible subscription.',
  'es':
      'Renueva o reactiva una suscripción que dé acceso a esta carta de compatibilidad para volver a leerla.',
  'fr':
      'Renouvelez ou réactivez un abonnement donnant accès à cette lettre de compatibilité pour la relire.',
  'zh': '续订或重新激活符合条件的订阅后，可再次阅读这封契合度来信。',
  'ja': 'この相性の手紙をもう一度読むには、対象のプランを更新するか、再び有効にしてください。',
  'ko': '이 궁합 편지를 다시 읽으려면 해당 편지를 볼 수 있는 구독을 갱신하거나 다시 활성화해 주세요.',
  'vi':
      'Để đọc lại thư luận giải tương hợp này, hãy gia hạn hoặc kích hoạt lại gói đăng ký đủ điều kiện.',
};

const currentTransitCopy = <String, String>{
  'ar': 'الآن',
  'de': 'Aktuell',
  'en': 'Now',
  'es': 'Ahora',
  'fr': 'En cours',
  'hi': 'अभी',
  'id': 'Saat ini',
  'it': 'Ora',
  'ja': '現在',
  'ko': '현재',
  'nl': 'Nu',
  'pl': 'Teraz',
  'pt': 'Agora',
  'ru': 'Сейчас',
  'th': 'ขณะนี้',
  'tr': 'Şu an',
  'vi': 'Hiện tại',
  'zh': '当前',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('current transit copy covers every supported locale', () {
    expect(
      currentTransitCopy.keys.toSet(),
      AppLocalizations.supportedLocales
          .map((locale) => locale.languageCode)
          .toSet(),
    );
  });

  for (final locale in AppLocalizations.supportedLocales) {
    test('The Priest stays a proper name in ${locale.languageCode}', () async {
      final l10n = await AppLocalizations.delegate.load(locale);
      expect(l10n.conversationDetailPriestLabel, 'The Priest');
      expect(l10n.rectificationQaPriestName, 'The Priest');
      for (final label in [
        l10n.homeChatWithPriest,
        l10n.conversationAskTitle,
        l10n.chartCycleAskPriest,
        l10n.calendarAskPriest,
        l10n.conversationLocationPermissionTitle,
        l10n.onboardingSlide1Title,
        l10n.journalAiOptinConsentTitle,
        l10n.conversationDetailPriestReadingLabel,
        l10n.conversationComposeQuoteLabel,
        l10n.conversationLocationPermissionDescription,
        l10n.rectificationQaWaitingLabel,
        l10n.proAskPriestDaily,
        l10n.synastryPendingSubtitle,
      ]) {
        expect(label, contains('The Priest'));
      }
    });
  }

  for (final entry in currentTransitCopy.entries) {
    test('ongoing transit date copy is localized in ${entry.key}', () async {
      final l10n = await AppLocalizations.delegate.load(Locale(entry.key));
      expect(l10n.homeTransitOrbitToday, entry.value);
    });
  }

  for (final entry in approvedDepthCopy.entries) {
    test('deep reading and expired access copy in ${entry.key}', () async {
      final l10n = await AppLocalizations.delegate.load(Locale(entry.key));
      expect(ReadingDepthEnum.deep.title(l10n), entry.value[0]);
      expect(ReadingDepthEnum.deep.description(l10n), entry.value[1]);
      expect(
        l10n.synastryReadingLockedDescription,
        approvedLockedCopy[entry.key],
      );
    });
  }

  test('English rectification wording preserves the two-line question', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(
      l10n.onboardingSlide4Description,
      '"Why doesn\'t astrology seem accurate to me?"\nYour birth time could be one factor—explore how.',
    );
    expect(
      l10n.rectificationScreeningNotePlaceholder,
      'E.g., my mom said I was born around lunchtime, approximately 11 a.m. to 1 p.m.',
    );
  });

  test(
    'Vietnamese distinguishes romantic relationships and purchase cost',
    () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('vi'));
      expect(
        l10n.onboardingInterestLovePartnership,
        'Tình yêu / Mối quan hệ tình cảm',
      );
      expect(
        l10n.conversationSuggestionGeneralBigPurchase,
        'Mình đang tính mua một thứ khá đắt tiền. Nên mua ngay hay chờ thêm?',
      );
    },
  );

  test('Korean relative timestamps preserve counts and say ago', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('ko'));
    expect(l10n.notificationElapsedMinutes(2), '2분 전');
    expect(l10n.notificationElapsedHours(2), '2시간 전');
    expect(l10n.notificationElapsedDays(2), '2일 전');
    expect(l10n.notificationElapsedWeeks(2), '2주 전');
    expect(l10n.notificationElapsedMonths(2), '2개월 전');
    expect(l10n.notificationElapsedYears(2), '2년 전');
    expect(
      l10n.conversationSuggestionWorkGrowSavings,
      '모아둔 돈이 조금 있어요. 이 돈을 불리려면 어떤 관점에서 접근하면 좋을까요?',
    );
  });
}
