import 'dart:convert';
import 'dart:io';

const conversationSuggestionIds = {
  'general': [
    'unexpectedTurns',
    'importantDay',
    'planWeek',
    'tomorrowFocus',
    'weeklyTheme',
    'turningPoints',
    'majorChoice',
    'getaway',
    'newCity',
    'ownHome',
    'bigPurchase',
    'refreshLook',
    'growthChapter',
    'repeatingPattern',
    'roughPatch',
    'anchor',
    'goodSeason',
    'dream',
    'rituals',
    'yearLesson',
  ],
  'self': [
    'trueSelf',
    'naturalGifts',
    'selfTrust',
    'selfAcceptance',
    'nextGrowth',
    'joy',
    'overthinking',
    'intuition',
    'quietPractice',
    'centeredTime',
    'steadyMood',
    'motivation',
    'lighterLoad',
    'direction',
    'unwind',
    'dailyRoutine',
    'moneyRelationship',
    'emotionalNeeds',
    'selfKindness',
    'selfCare',
  ],
  'love': [
    'deepLove',
    'comingLove',
    'yearAhead',
    'rightPerson',
    'unnoticedFeelings',
    'newConnection',
    'futurePartner',
    'openUp',
    'date',
    'partnerQualities',
    'compatibility',
    'growCloser',
    'harmfulHabits',
    'sharedFuture',
    'reconnect',
    'pushPull',
    'sharedHome',
    'marriage',
    'pastRelationship',
    'breakupHealing',
  ],
  'social': [
    'supportiveRelationships',
    'expectations',
    'firstImpression',
    'gathering',
    'friendMoney',
    'askSupport',
    'familyExpectations',
    'newFriends',
    'compatibleFriends',
    'betterFriend',
    'makeAmends',
    'familyRelationship',
    'relatives',
    'boundaries',
    'loneliness',
    'expression',
    'gentleRejection',
    'community',
    'reunion',
    'giveBack',
  ],
  'work': [
    'careerGrowth',
    'raise',
    'meaningfulWork',
    'stayOrLeave',
    'jobSearch',
    'bossRelationship',
    'biggerRole',
    'leadership',
    'heardIdeas',
    'careerDirection',
    'naturalTalents',
    'ownBoss',
    'businessLaunch',
    'businessPartner',
    'businessRecovery',
    'backToSchool',
    'studyStyle',
    'exam',
    'financialSecurity',
    'growSavings',
  ],
};

Map<String, Map<String, List<String>>> loadConversationSuggestionCopy() {
  final bundles = {
    for (final locale in ['en', 'vi'])
      locale:
          jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
              as Map<String, dynamic>,
  };
  String capitalize(String value) =>
      value[0].toUpperCase() + value.substring(1);
  return {
    for (final topic in conversationSuggestionIds.entries)
      topic.key: {
        for (final bundle in bundles.entries)
          bundle.key: [
            for (final id in topic.value)
              bundle.value['conversationSuggestion${capitalize(topic.key)}${capitalize(id)}']
                  as String,
          ],
      },
  };
}
