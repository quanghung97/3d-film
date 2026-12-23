import 'package:injectable/injectable.dart';
import 'package:astara/core/analytics/analytics_event.dart';
import 'package:astara/core/analytics/analytics_param.dart';
import 'package:astara/core/analytics/analytics_reporting.dart';
import 'package:astara/core/analytics/analytics_user_property.dart';
import 'package:astara/core/analytics/analytics_value.dart';
import 'package:astara/core/analytics/i_analytics_service.dart';
import 'package:astara/core/constants/app_constants.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/interpretation/entities/interpretation.dart';
import 'package:astara/domain/journal/entities/journal_entry.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/rectification/entities/rectification_session.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/entities/synastry_wallet.dart';

/// Reports product events using the typed Firebase Analytics seam.
///
/// Feature code calls semantic methods here rather than assembling event names
/// and parameter maps itself. [logEvent] remains the single common boundary
/// for every custom event.
@lazySingleton
class EventTrackingManager {
  EventTrackingManager(this._analytics);

  final IAnalyticsService _analytics;
  final _lastProperties = <AnalyticsUserProperty, AnalyticsValue?>{};
  final _consumedAhaAccounts = <String>{};

  Future<void> reportAhaMomentViewed(
    UserEntity? user, {
    required bool firstFreeView,
  }) async {
    if (user == null ||
        !firstFreeView ||
        !user.hasCompletedOnboarding ||
        !_consumedAhaAccounts.add(user.id)) {
      return;
    }
    final interest = user.interests?.firstOrNull;
    await logEvent(
      AnalyticsEvent.ahaMomentViewed,
      parameters: {
        if (interest != null) AnalyticsParam.interest: interest.analyticsValue,
        AnalyticsParam.accountId: AnalyticsValue.text(user.id),
      },
    );
    await setUserPropertyIfChanged(
      AnalyticsUserProperty.ahaMomentConsumed,
      const AnalyticsValue.flag(value: true),
    );
  }

  Future<void> reportRectificationStart({required String attempt}) => logEvent(
    AnalyticsEvent.rectificationStart,
    parameters: {
      AnalyticsParam.attempt: AnalyticsValue.text(attempt),
      AnalyticsParam.billedBy: const AnalyticsValue.text('quota_only'),
    },
  );

  Future<void> reportRectificationOptionsReady({
    required int optionCount,
    required String sessionId,
  }) => logEvent(
    AnalyticsEvent.rectificationOptionsReady,
    parameters: {
      AnalyticsParam.optionCount: AnalyticsValue.count(optionCount),
      AnalyticsParam.sessionId: AnalyticsValue.text(sessionId),
    },
  );

  Future<void> reportRectificationApplied(RectificationSession session) async {
    final freeSwapUntil = session.freeSwapUntil;
    logEvent(
      AnalyticsEvent.rectificationApply,
      parameters: {
        AnalyticsParam.sessionId: AnalyticsValue.text(session.id),
        if (freeSwapUntil != null)
          AnalyticsParam.freeSwapUntil: _dateValue(freeSwapUntil),
      },
    );
    logEvent(
      AnalyticsEvent.lifeMapUnlock,
      parameters: {AnalyticsParam.source: const AnalyticsValue.text('rectify')},
    );
    setUserPropertyIfChanged(
      AnalyticsUserProperty.appMode,
      AccessMode.lifeMap.analyticsValue,
    );
    setUserPropertyIfChanged(
      AnalyticsUserProperty.freeSwapUntil,
      freeSwapUntil == null ? null : _dateValue(freeSwapUntil),
    );
  }

  Future<void> reportRectificationSwapped(String sessionId) => logEvent(
    AnalyticsEvent.rectificationSwap,
    parameters: {
      AnalyticsParam.sessionId: AnalyticsValue.text(sessionId),
      AnalyticsParam.withinWindow: const AnalyticsValue.flag(value: true),
    },
  );

  AnalyticsValue _dateValue(DateTime value) =>
      AnalyticsValue.text(value.toIso8601String().split('T').first);

  void reportSignIn(UserEntity user, SocialAuthProvider provider) {
    final method = provider.analyticsValue;
    logEvent(
      user.isNewUser ? AnalyticsEvent.signUp : AnalyticsEvent.login,
      parameters: {AnalyticsParam.method: method},
    );
    setUserPropertyIfChanged(
      AnalyticsUserProperty.userId,
      AnalyticsValue.text(user.id),
    );
    setUserPropertyIfChanged(AnalyticsUserProperty.authMethod, method);
    // A login snapshot is not evidence of an entitlement transition.
  }

  Future<void> reportOnboardingStep(
    OnboardingCheckpointSubmission submission,
    UserEntity user,
  ) => logEvent(
    AnalyticsEvent.onboardingStepComplete,
    parameters: {
      AnalyticsParam.stepName: submission.checkpoint.analyticsValue,
      AnalyticsParam.hasBirthTime: AnalyticsValue.flag(
        value: hasBirthTime(user),
      ),
    },
  );

  Future<void> markTutorialPending() => _analytics.markTutorialPending();

  Future<void> reportOnboardingComplete(
    OnboardingCheckpointSubmission submission,
    UserEntity user,
  ) async {
    if (submission.checkpoint == OnboardingCheckpoint.consent) {
      await logEvent(
        AnalyticsEvent.consentAccepted,
        parameters: {
          AnalyticsParam.consentVersion: const AnalyticsValue.text(
            AppConstants.consentVersion,
          ),
        },
      );
      await setUserPropertyIfChanged(
        AnalyticsUserProperty.consentVersion,
        const AnalyticsValue.text(AppConstants.consentVersion),
      );
    }
    final mode = user.birthTimeKnowledge == BirthTimeKnowledge.unknown
        ? AccessMode.journal
        : user.accessMode ??
              (hasBirthTime(user) ? AccessMode.lifeMap : AccessMode.journal);
    final interest = user.interests?.firstOrNull;
    await logEvent(
      AnalyticsEvent.onboardingComplete,
      parameters: {
        AnalyticsParam.mode: mode.analyticsValue,
        if (interest != null) AnalyticsParam.interest: interest.analyticsValue,
      },
    );
    await setUserPropertyIfChanged(
      AnalyticsUserProperty.appMode,
      mode.analyticsValue,
    );
    await setUserPropertyIfChanged(
      AnalyticsUserProperty.hasBirthTime,
      AnalyticsValue.flag(value: hasBirthTime(user)),
    );
    if (interest != null) {
      await setUserPropertyIfChanged(
        AnalyticsUserProperty.primaryInterest,
        interest.analyticsValue,
      );
    }
    if (user.readingVoice case final voice?) {
      await setUserPropertyIfChanged(
        AnalyticsUserProperty.interpretationStyle,
        voice.analyticsValue,
      );
    }
    if (user.readingLength case final length?) {
      await setUserPropertyIfChanged(
        AnalyticsUserProperty.interpretationLength,
        length.analyticsValue,
      );
    }
  }

  bool hasBirthTime(UserEntity user) =>
      user.birthHour != null && user.birthMinute != null;

  Future<void> reportJournalPinSet() => logEvent(AnalyticsEvent.journalPinSet);

  Future<void> reportJournalUnlock({required bool success, int? failCount}) =>
      logEvent(
        AnalyticsEvent.journalUnlock,
        parameters: {
          AnalyticsParam.success: AnalyticsValue.flag(value: success),
          if (failCount != null)
            AnalyticsParam.failCount: AnalyticsValue.count(failCount),
        },
      );

  Future<void> reportJournalLocked() =>
      logEvent(AnalyticsEvent.journalLocked3h);

  Future<void> reportJournalEntryCreated(JournalEntry entry) => logEvent(
    AnalyticsEvent.journalEntryCreate,
    parameters: {AnalyticsParam.entryId: AnalyticsValue.text(entry.id)},
  );

  Future<void> reportJournalEntryUpdated(JournalEntry entry) => logEvent(
    AnalyticsEvent.journalEntryUpdate,
    parameters: {AnalyticsParam.entryId: AnalyticsValue.text(entry.id)},
  );

  Future<void> reportJournalEntryDeleted(String id) => logEvent(
    AnalyticsEvent.journalEntryDelete,
    parameters: {AnalyticsParam.entryId: AnalyticsValue.text(id)},
  );

  Future<void> reportInterpretationViewed(Interpretation interpretation) =>
      logEvent(
        AnalyticsEvent.interpretationView,
        parameters: {
          AnalyticsParam.domain: interpretation.domain.analyticsValue,
          AnalyticsParam.period: interpretation.timeScope.analyticsValue,
          AnalyticsParam.style:
              interpretation.interpretationStyle.analyticsValue,
        },
      );

  Future<void> reportStyleChanged(
    ReadingVoiceEnum previous,
    ReadingVoiceEnum voice,
  ) async {
    if (previous == voice) return;
    await logEvent(
      AnalyticsEvent.interpretationStyleChange,
      parameters: {
        AnalyticsParam.fromStyle: previous.analyticsValue,
        AnalyticsParam.toStyle: voice.analyticsValue,
        AnalyticsParam.source: const AnalyticsValue.text('settings'),
      },
    );
    await setUserPropertyIfChanged(
      AnalyticsUserProperty.interpretationStyle,
      voice.analyticsValue,
    );
  }

  Future<void> reportLengthChanged(
    ReadingDepthEnum previous,
    ReadingDepthEnum depth,
  ) async {
    if (previous == depth) return;
    await logEvent(
      AnalyticsEvent.interpretationLengthChange,
      parameters: {
        AnalyticsParam.fromLength: previous.analyticsValue,
        AnalyticsParam.toLength: depth.analyticsValue,
        AnalyticsParam.source: const AnalyticsValue.text('settings'),
      },
    );
    await setUserPropertyIfChanged(
      AnalyticsUserProperty.interpretationLength,
      depth.analyticsValue,
    );
  }

  Future<void> reportCheckoutInitiated(StoreProductId productId) =>
      _analytics.logCheckoutInitiated(productId);

  Future<void> reportPaywallViewed(String reason) => logEvent(
    AnalyticsEvent.paywallView,
    parameters: {AnalyticsParam.reason: AnalyticsValue.text(reason)},
  );

  Future<void> reportPurchaseVerified({
    required VerifiedPurchaseEnvironment environment,
    required String eventId,
    required String productId,
    required String plan,
    required double value,
    required String currency,
  }) => _analytics.logPurchase(
    environment: environment,
    eventId: eventId,
    productId: productId,
    plan: plan,
    value: value,
    currency: currency,
  );

  Future<void> reportTrialStarted({
    required VerifiedPurchaseEnvironment environment,
    required String eventId,
    required String productId,
    required String trialEndsAt,
  }) async {
    if (environment == VerifiedPurchaseEnvironment.unknown) return;
    if (environment == VerifiedPurchaseEnvironment.sandbox) {
      await reportSandboxPurchase(
        eventId: eventId,
        productId: productId,
        isTrial: true,
      );
      return;
    }
    await _analytics.logEvent(
      AnalyticsEvent.startTrial,
      purchaseEnvironment: environment,
      parameters: {
        AnalyticsParam.eventId: AnalyticsValue.text(eventId),
        AnalyticsParam.productId: AnalyticsValue.text(productId),
        AnalyticsParam.plan: PaymentPlan.pro.analyticsValue,
        AnalyticsParam.trialEndsAt: AnalyticsValue.text(trialEndsAt),
      },
    );
  }

  Future<void> reportSandboxPurchase({
    required String eventId,
    required String productId,
    bool isTrial = false,
  }) => _analytics.logEvent(
    isTrial ? AnalyticsEvent.startTrialSandbox : AnalyticsEvent.purchaseSandbox,
    purchaseEnvironment: VerifiedPurchaseEnvironment.sandbox,
    parameters: {
      AnalyticsParam.eventId: AnalyticsValue.text(eventId),
      AnalyticsParam.productId: AnalyticsValue.text(productId),
      AnalyticsParam.plan: PaymentPlan.pro.analyticsValue,
    },
  );

  Future<void> reportAppStorePurchaseVerified(
    String transactionId, {
    required VerifiedPurchaseEnvironment environment,
    required String eventId,
  }) => _analytics.logAppStoreTransaction(
    transactionId,
    environment: environment,
    eventId: eventId,
  );

  Future<void> reportRestoreSucceeded({required int plansRestored}) => logEvent(
    AnalyticsEvent.restorePurchase,
    parameters: {
      AnalyticsParam.plansRestored: AnalyticsValue.count(plansRestored),
    },
  );

  Future<void> reportPurchaseVerifyFailed({
    required String productId,
    required String reason,
  }) => logEvent(
    AnalyticsEvent.iapVerifyFail,
    parameters: {
      AnalyticsParam.productId: AnalyticsValue.text(productId),
      AnalyticsParam.errorCode: AnalyticsValue.text(reason),
    },
  );

  /// Avoid repeat writes within this app session. The backend remains the
  /// source of truth for entitlement and quota transitions.
  Future<void> setUserPropertyIfChanged(
    AnalyticsUserProperty property,
    AnalyticsValue? value,
  ) async {
    if (_lastProperties.containsKey(property) &&
        _lastProperties[property] == value) {
      return;
    }
    _lastProperties[property] = value;
    await _analytics.setUserProperty(property, value);
  }

  /// Records one accepted Ask without exposing the question content.
  Future<void> reportQuestionSubmitted({required int length}) => logEvent(
    AnalyticsEvent.askQuestionSubmit,
    parameters: {
      AnalyticsParam.length: AnalyticsValue.count(length),
      AnalyticsParam.structureOk: const AnalyticsValue.flag(value: true),
    },
  );

  /// Records a validation rejection without exposing the question content.
  Future<void> reportQuestionRejected(AppFailure failure) => logEvent(
    AnalyticsEvent.askQuestionRejected,
    parameters: {
      AnalyticsParam.reason: AnalyticsValue.text(failure.reason.name),
    },
  );

  /// Records a quota rejection using the authoritative entitlement snapshot.
  Future<void> reportAskQuotaExhausted(PaymentStateSnapshotEntity snapshot) =>
      logEvent(
        AnalyticsEvent.askQuotaExhausted,
        parameters: {
          AnalyticsParam.plan: snapshot.entitlement.plan.analyticsValue,
          AnalyticsParam.quota: AnalyticsValue.count(
            snapshot.conversationQuota.limit,
          ),
        },
      );

  /// Records an accepted Synastry request that was within its current quota.
  Future<void> reportSynastryRequested() => logEvent(
    AnalyticsEvent.synastryRequest,
    parameters: {
      AnalyticsParam.withinQuota: const AnalyticsValue.flag(value: true),
    },
  );

  Future<void> reportAccountDeleted() => logEvent(AnalyticsEvent.accountDelete);

  Future<void> reportAiJournalOptInChanged(bool enabled) async {
    final value = AnalyticsValue.flag(value: enabled);
    await logEvent(
      AnalyticsEvent.aiJournalOptInChange,
      parameters: {AnalyticsParam.optIn: value},
    );
    await setUserPropertyIfChanged(AnalyticsUserProperty.aiJournalOptIn, value);
  }

  Future<void> reportProfileAdded(
    SynastryWallet wallet, {
    SynastryRelationshipIntent? relation,
  }) async {
    final slotUsed = AnalyticsValue.count(wallet.profilesUsed);
    final slotLimit = AnalyticsValue.count(wallet.profileCap);
    await logEvent(
      AnalyticsEvent.profileAdd,
      parameters: {
        AnalyticsParam.slotUsed: slotUsed,
        AnalyticsParam.slotLimit: slotLimit,
        if (relation != null)
          AnalyticsParam.relationTag: relation.analyticsValue,
      },
    );
    await setUserPropertyIfChanged(
      AnalyticsUserProperty.profileSlotUsed,
      slotUsed,
    );
    await setUserPropertyIfChanged(
      AnalyticsUserProperty.profileSlotLimit,
      slotLimit,
    );
  }

  Future<void> reportProfileSlotPurchased({
    required int amount,
    required int balanceAfter,
  }) => logEvent(
    AnalyticsEvent.profileSlotPurchase,
    parameters: {
      AnalyticsParam.amount: AnalyticsValue.count(amount),
      AnalyticsParam.balanceAfter: AnalyticsValue.count(balanceAfter),
    },
  );

  Future<void> reportSynastryExtraPurchased({required int amount}) => logEvent(
    AnalyticsEvent.synastryPurchaseExtra,
    parameters: {AnalyticsParam.amount: AnalyticsValue.count(amount)},
  );

  Future<void> reportLifestyleViewed({required bool personalized}) => logEvent(
    AnalyticsEvent.lifestyleView,
    parameters: {
      AnalyticsParam.personalized: AnalyticsValue.flag(value: personalized),
    },
  );

  Future<void> reportCareerFinanceViewed() =>
      logEvent(AnalyticsEvent.careerFinanceView);

  Future<void> reportSubscriptionDropped(PaymentPlan previousPlan) async {
    await logEvent(
      AnalyticsEvent.subscriptionDrop,
      parameters: {AnalyticsParam.previousPlan: previousPlan.analyticsValue},
    );
    await setUserPropertyIfChanged(
      AnalyticsUserProperty.plan,
      PaymentPlan.free.analyticsValue,
    );
  }

  /// Common typed event entry point used by all semantic report methods.
  Future<void> logEvent(
    AnalyticsEvent event, {
    Map<AnalyticsParam, AnalyticsValue>? parameters,
  }) => _analytics.logEvent(event, parameters: parameters);
}
