import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';

/// Upcoming transits as the Home orbit receives them from
/// `ITransitRepository.loadUpcoming` — one per Navagraha, soonest first, so a
/// journey can turn the orbit through every planet's artwork.
///
/// The soonest one carries everything an upcoming card can: a window, the
/// technical note and the suggested questions the composer opens with.
abstract final class UpcomingTransitFixtures {
  static final transits = <TransitEvent>[
    TransitEvent(
      id: 'upcoming-sun',
      planet: AstrologyPlanet.sun,
      type: TransitEventType.nakshatraChange,
      sign: ZodiacSign.virgo,
      nakshatra: 'Hasta',
      occursAt: DateTime(2026, 9, 28, 6, 15),
      entryAt: DateTime(2026, 9, 17, 4, 30),
      exitAt: DateTime(2026, 10, 17, 4, 30),
      astroNote:
          'Sun transits your 6th house in Virgo during your Venus–Mercury '
          'period, which ends on 12 Jan 2027.',
      chatQuestions: [
        'How can I make the most of this stretch at work?',
        'What should I prioritize now?',
      ],
      title: 'A brighter sense of purpose',
      description:
          'The Sun crosses the last degrees of Virgo, steadying your '
          'routines and showing where your effort truly shines. '
          'It is a good stretch to look honestly at how you spend your days '
          'and to drop the tasks that only keep you busy. '
          'Small, careful improvements to your health, your work and your home '
          'add up faster than one grand gesture. '
          'Others notice the quiet competence you bring, and a word of '
          'recognition may arrive from someone you respect. '
          'The lesson is to serve without losing yourself: help generously, '
          'but keep enough light for your own purpose. '
          'As the Sun prepares to leave Virgo, let your plans become clearer '
          'and more personal, ready to shine in the season ahead.',
    ),
    TransitEvent(
      id: 'upcoming-moon',
      planet: AstrologyPlanet.moon,
      type: TransitEventType.nakshatraChange,
      sign: ZodiacSign.libra,
      nakshatra: 'Swati',
      occursAt: DateTime(2026, 10, 9, 9, 41),
      title: 'A changing rhythm around marriage',
      description:
          'North Node moves into another quarter of its lunar mansion, '
          'adjusting the rhythm around commitment and the promises you keep. '
          'Feelings that were settled may stir again, asking you to look at '
          'what a partnership truly needs from you now. '
          'This is not a time for dramatic decisions, but for listening '
          'closely to the small signals in your closest bonds. '
          'Conversations about the future, family or shared responsibilities '
          'can open naturally if you approach them gently. '
          'You may also notice old expectations you carried from others, and '
          'wonder which of them still belong to you. '
          'Let the Moon\'s changing light remind you that every relationship '
          'has its phases; patience now builds trust that lasts.',
    ),
    TransitEvent(
      id: 'upcoming-mars',
      planet: AstrologyPlanet.mars,
      type: TransitEventType.signChange,
      sign: ZodiacSign.leo,
      nakshatra: 'Magha',
      occursAt: DateTime(2026, 10, 14, 18, 20),
      title: 'Courage to finish what you started',
      description:
          'Mars enters a new nakshatra, lending drive to unfinished work and '
          'sharpening your appetite for decisive moves. '
          'Projects you set aside out of doubt or fatigue now ask to be picked '
          'up again and carried to the end. '
          'Your energy is strong, but it works best when aimed at one clear '
          'goal rather than scattered across many. '
          'Expect quicker reactions, both your own and other people\'s; a '
          'pause before you speak saves needless conflict. '
          'Physical activity helps channel the heat of this transit, keeping '
          'restlessness from turning into irritation. '
          'Used wisely, Mars gives you the courage to lead, to stand up for '
          'what matters and to finish strong.',
    ),
    TransitEvent(
      id: 'upcoming-mercury',
      planet: AstrologyPlanet.mercury,
      type: TransitEventType.signChange,
      sign: ZodiacSign.libra,
      nakshatra: 'Chitra',
      occursAt: DateTime(2026, 10, 24, 11, 5),
      title: 'Conversations that clear the air',
      description:
          'Mercury settles into Libra, making it easier to name what has '
          'gone unsaid and find words both sides can accept. '
          'Negotiations, agreements and delicate conversations go more '
          'smoothly when you lead with fairness. '
          'You may find yourself weighing options for longer than usual; that '
          'care is useful, as long as it ends in a choice. '
          'Writing, studying and sharing ideas with a partner or colleague '
          'bring clarity you could not reach alone. '
          'Watch for the urge to keep the peace by staying silent, because '
          'unspoken tension tends to grow. '
          'By the end of this period, a misunderstanding may finally resolve, '
          'leaving room for a more honest connection.',
    ),
    TransitEvent(
      id: 'upcoming-jupiter',
      planet: AstrologyPlanet.jupiter,
      type: TransitEventType.direct,
      sign: ZodiacSign.cancer,
      nakshatra: 'Pushya',
      occursAt: DateTime(2026, 11, 3, 4, 30),
      title: 'Room to grow through teaching',
      description:
          'Jupiter turns direct, reopening paths of study and mentorship '
          'that felt stalled over the summer. '
          'Teachers, mentors and guides appear more readily, and you may find '
          'yourself becoming one for someone else. '
          'Plans for travel, higher learning or a meaningful course of study '
          'can move forward after months of waiting. '
          'Your sense of faith and optimism returns, making it easier to '
          'believe that patient effort will be rewarded. '
          'Be careful not to promise more than you can give; Jupiter expands '
          'everything, including commitments. '
          'Share what you know generously, and the wisdom you pass on will '
          'return to you in unexpected ways.',
    ),
    TransitEvent(
      id: 'upcoming-venus',
      planet: AstrologyPlanet.venus,
      type: TransitEventType.nakshatraChange,
      sign: ZodiacSign.scorpio,
      nakshatra: 'Anuradha',
      occursAt: DateTime(2026, 11, 15, 21, 10),
      title: 'Warmth returns to close bonds',
      description:
          'Venus moves through Scorpio, deepening loyalty and inviting '
          'honest affection over polite distance. '
          'Relationships ask for depth now, and surface-level pleasantries '
          'feel less satisfying than real closeness. '
          'You may want to repair a bond that grew cold, or to express '
          'feelings you have kept carefully hidden. '
          'Shared finances, gifts and resources come into focus, inviting open '
          'talk about what each person contributes. '
          'Intensity can slip into jealousy or control if trust is weak, so '
          'choose vulnerability over guarding yourself. '
          'Approached with sincerity, this transit can make a loving '
          'connection feel warmer and more secure than before.',
    ),
    TransitEvent(
      id: 'upcoming-saturn',
      planet: AstrologyPlanet.saturn,
      type: TransitEventType.retrograde,
      sign: ZodiacSign.pisces,
      nakshatra: 'Uttara Bhadrapada',
      occursAt: DateTime(2026, 11, 27, 14),
      title: 'Steady work, lasting results',
      description:
          'Saturn holds its station in Pisces, rewarding patient effort and '
          'asking you to finish one commitment at a time. '
          'Progress may feel slow, yet each careful step lays a foundation '
          'that will hold for years to come. '
          'Responsibilities you have been avoiding return, and facing them now '
          'is far easier than facing them later. '
          'Quiet routines, rest and spiritual practice help you carry the '
          'weight of Saturn without growing discouraged. '
          'Boundaries matter: say no to what drains you so you can keep your '
          'promises to what truly matters. '
          'When this period ends, you will see clearly how much your '
          'discipline has built, piece by patient piece.',
    ),
    TransitEvent(
      id: 'upcoming-rahu',
      planet: AstrologyPlanet.rahu,
      type: TransitEventType.nakshatraChange,
      sign: ZodiacSign.aquarius,
      nakshatra: 'Shatabhisha',
      occursAt: DateTime(2026, 12, 9, 2, 45),
      title: 'A pull toward the unfamiliar',
      description:
          'Rahu stirs your curiosity, drawing you toward new circles, '
          'foreign ideas and unexpected ambitions. '
          'You may feel drawn to people, places or technologies that seemed '
          'outside your world only a short time ago. '
          'New opportunities can appear suddenly, but take time to separate '
          'genuine growth from passing temptation. '
          'Restlessness is a sign that part of you wants change; listen to it '
          'without rushing to overturn everything. '
          'Stay grounded in your values, since Rahu can magnify desire until '
          'it clouds your judgement. '
          'Explored with awareness, this pull toward the unfamiliar can open a '
          'path you would never have imagined.',
    ),
    TransitEvent(
      id: 'upcoming-ketu',
      planet: AstrologyPlanet.ketu,
      type: TransitEventType.padaChange,
      sign: ZodiacSign.leo,
      nakshatra: 'Purva Phalguni',
      occursAt: DateTime(2026, 12, 21, 16, 30),
      title: 'Letting go of an old pattern',
      description:
          'Ketu loosens your attachment to a habit that no longer serves '
          'you, clearing space for quieter, inward growth. '
          'You may notice that certain ambitions or relationships feel less '
          'important than they once did. '
          'This detachment is not loss but release, allowing energy to return '
          'to what is essential and true for you. '
          'Meditation, solitude and reflection come more naturally, and old '
          'memories may surface to be understood. '
          'Avoid cutting ties too abruptly; let what is ending fall away '
          'gently, with gratitude for what it taught you. '
          'As the year closes, Ketu leaves you lighter, clearer and ready to '
          'begin again with a simpler heart.',
    ),
  ];
}
