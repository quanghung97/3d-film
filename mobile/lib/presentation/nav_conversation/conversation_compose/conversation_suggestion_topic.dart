import 'package:lifelight/l10n/app_localizations.dart';

enum ConversationSuggestionTopic { general, self, love, social, work }

extension ConversationSuggestionTopicCopy on ConversationSuggestionTopic {
  String label(AppLocalizations l10n) => switch (this) {
    ConversationSuggestionTopic.general =>
      l10n.conversationSuggestionTopicGeneral,
    ConversationSuggestionTopic.self => l10n.conversationSuggestionTopicSelf,
    ConversationSuggestionTopic.love => l10n.conversationSuggestionTopicLove,
    ConversationSuggestionTopic.social =>
      l10n.conversationSuggestionTopicSocial,
    ConversationSuggestionTopic.work => l10n.conversationSuggestionTopicWork,
  };

  List<(String, String)> questions(AppLocalizations l10n) => switch (this) {
    ConversationSuggestionTopic.general => [
      (
        'general.unexpectedTurns',
        l10n.conversationSuggestionGeneralUnexpectedTurns,
      ),
      ('general.importantDay', l10n.conversationSuggestionGeneralImportantDay),
      ('general.planWeek', l10n.conversationSuggestionGeneralPlanWeek),
      (
        'general.tomorrowFocus',
        l10n.conversationSuggestionGeneralTomorrowFocus,
      ),
      ('general.weeklyTheme', l10n.conversationSuggestionGeneralWeeklyTheme),
      (
        'general.turningPoints',
        l10n.conversationSuggestionGeneralTurningPoints,
      ),
      ('general.majorChoice', l10n.conversationSuggestionGeneralMajorChoice),
      ('general.getaway', l10n.conversationSuggestionGeneralGetaway),
      ('general.newCity', l10n.conversationSuggestionGeneralNewCity),
      ('general.ownHome', l10n.conversationSuggestionGeneralOwnHome),
      ('general.bigPurchase', l10n.conversationSuggestionGeneralBigPurchase),
      ('general.refreshLook', l10n.conversationSuggestionGeneralRefreshLook),
      (
        'general.growthChapter',
        l10n.conversationSuggestionGeneralGrowthChapter,
      ),
      (
        'general.repeatingPattern',
        l10n.conversationSuggestionGeneralRepeatingPattern,
      ),
      ('general.roughPatch', l10n.conversationSuggestionGeneralRoughPatch),
      ('general.anchor', l10n.conversationSuggestionGeneralAnchor),
      ('general.goodSeason', l10n.conversationSuggestionGeneralGoodSeason),
      ('general.dream', l10n.conversationSuggestionGeneralDream),
      ('general.rituals', l10n.conversationSuggestionGeneralRituals),
      ('general.yearLesson', l10n.conversationSuggestionGeneralYearLesson),
    ],
    ConversationSuggestionTopic.self => [
      ('self.trueSelf', l10n.conversationSuggestionSelfTrueSelf),
      ('self.naturalGifts', l10n.conversationSuggestionSelfNaturalGifts),
      ('self.selfTrust', l10n.conversationSuggestionSelfSelfTrust),
      ('self.selfAcceptance', l10n.conversationSuggestionSelfSelfAcceptance),
      ('self.nextGrowth', l10n.conversationSuggestionSelfNextGrowth),
      ('self.joy', l10n.conversationSuggestionSelfJoy),
      ('self.overthinking', l10n.conversationSuggestionSelfOverthinking),
      ('self.intuition', l10n.conversationSuggestionSelfIntuition),
      ('self.quietPractice', l10n.conversationSuggestionSelfQuietPractice),
      ('self.centeredTime', l10n.conversationSuggestionSelfCenteredTime),
      ('self.steadyMood', l10n.conversationSuggestionSelfSteadyMood),
      ('self.motivation', l10n.conversationSuggestionSelfMotivation),
      ('self.lighterLoad', l10n.conversationSuggestionSelfLighterLoad),
      ('self.direction', l10n.conversationSuggestionSelfDirection),
      ('self.unwind', l10n.conversationSuggestionSelfUnwind),
      ('self.dailyRoutine', l10n.conversationSuggestionSelfDailyRoutine),
      (
        'self.moneyRelationship',
        l10n.conversationSuggestionSelfMoneyRelationship,
      ),
      ('self.emotionalNeeds', l10n.conversationSuggestionSelfEmotionalNeeds),
      ('self.selfKindness', l10n.conversationSuggestionSelfSelfKindness),
      ('self.selfCare', l10n.conversationSuggestionSelfSelfCare),
    ],
    ConversationSuggestionTopic.love => [
      ('love.deepLove', l10n.conversationSuggestionLoveDeepLove),
      ('love.comingLove', l10n.conversationSuggestionLoveComingLove),
      ('love.yearAhead', l10n.conversationSuggestionLoveYearAhead),
      ('love.rightPerson', l10n.conversationSuggestionLoveRightPerson),
      (
        'love.unnoticedFeelings',
        l10n.conversationSuggestionLoveUnnoticedFeelings,
      ),
      ('love.newConnection', l10n.conversationSuggestionLoveNewConnection),
      ('love.futurePartner', l10n.conversationSuggestionLoveFuturePartner),
      ('love.openUp', l10n.conversationSuggestionLoveOpenUp),
      ('love.date', l10n.conversationSuggestionLoveDate),
      (
        'love.partnerQualities',
        l10n.conversationSuggestionLovePartnerQualities,
      ),
      ('love.compatibility', l10n.conversationSuggestionLoveCompatibility),
      ('love.growCloser', l10n.conversationSuggestionLoveGrowCloser),
      ('love.harmfulHabits', l10n.conversationSuggestionLoveHarmfulHabits),
      ('love.sharedFuture', l10n.conversationSuggestionLoveSharedFuture),
      ('love.reconnect', l10n.conversationSuggestionLoveReconnect),
      ('love.pushPull', l10n.conversationSuggestionLovePushPull),
      ('love.sharedHome', l10n.conversationSuggestionLoveSharedHome),
      ('love.marriage', l10n.conversationSuggestionLoveMarriage),
      (
        'love.pastRelationship',
        l10n.conversationSuggestionLovePastRelationship,
      ),
      ('love.breakupHealing', l10n.conversationSuggestionLoveBreakupHealing),
    ],
    ConversationSuggestionTopic.social => [
      (
        'social.supportiveRelationships',
        l10n.conversationSuggestionSocialSupportiveRelationships,
      ),
      ('social.expectations', l10n.conversationSuggestionSocialExpectations),
      (
        'social.firstImpression',
        l10n.conversationSuggestionSocialFirstImpression,
      ),
      ('social.gathering', l10n.conversationSuggestionSocialGathering),
      ('social.friendMoney', l10n.conversationSuggestionSocialFriendMoney),
      ('social.askSupport', l10n.conversationSuggestionSocialAskSupport),
      (
        'social.familyExpectations',
        l10n.conversationSuggestionSocialFamilyExpectations,
      ),
      ('social.newFriends', l10n.conversationSuggestionSocialNewFriends),
      (
        'social.compatibleFriends',
        l10n.conversationSuggestionSocialCompatibleFriends,
      ),
      ('social.betterFriend', l10n.conversationSuggestionSocialBetterFriend),
      ('social.makeAmends', l10n.conversationSuggestionSocialMakeAmends),
      (
        'social.familyRelationship',
        l10n.conversationSuggestionSocialFamilyRelationship,
      ),
      ('social.relatives', l10n.conversationSuggestionSocialRelatives),
      ('social.boundaries', l10n.conversationSuggestionSocialBoundaries),
      ('social.loneliness', l10n.conversationSuggestionSocialLoneliness),
      ('social.expression', l10n.conversationSuggestionSocialExpression),
      (
        'social.gentleRejection',
        l10n.conversationSuggestionSocialGentleRejection,
      ),
      ('social.community', l10n.conversationSuggestionSocialCommunity),
      ('social.reunion', l10n.conversationSuggestionSocialReunion),
      ('social.giveBack', l10n.conversationSuggestionSocialGiveBack),
    ],
    ConversationSuggestionTopic.work => [
      ('work.careerGrowth', l10n.conversationSuggestionWorkCareerGrowth),
      ('work.raise', l10n.conversationSuggestionWorkRaise),
      ('work.meaningfulWork', l10n.conversationSuggestionWorkMeaningfulWork),
      ('work.stayOrLeave', l10n.conversationSuggestionWorkStayOrLeave),
      ('work.jobSearch', l10n.conversationSuggestionWorkJobSearch),
      (
        'work.bossRelationship',
        l10n.conversationSuggestionWorkBossRelationship,
      ),
      ('work.biggerRole', l10n.conversationSuggestionWorkBiggerRole),
      ('work.leadership', l10n.conversationSuggestionWorkLeadership),
      ('work.heardIdeas', l10n.conversationSuggestionWorkHeardIdeas),
      ('work.careerDirection', l10n.conversationSuggestionWorkCareerDirection),
      ('work.naturalTalents', l10n.conversationSuggestionWorkNaturalTalents),
      ('work.ownBoss', l10n.conversationSuggestionWorkOwnBoss),
      ('work.businessLaunch', l10n.conversationSuggestionWorkBusinessLaunch),
      ('work.businessPartner', l10n.conversationSuggestionWorkBusinessPartner),
      (
        'work.businessRecovery',
        l10n.conversationSuggestionWorkBusinessRecovery,
      ),
      ('work.backToSchool', l10n.conversationSuggestionWorkBackToSchool),
      ('work.studyStyle', l10n.conversationSuggestionWorkStudyStyle),
      ('work.exam', l10n.conversationSuggestionWorkExam),
      (
        'work.financialSecurity',
        l10n.conversationSuggestionWorkFinancialSecurity,
      ),
      ('work.growSavings', l10n.conversationSuggestionWorkGrowSavings),
    ],
  };
}
