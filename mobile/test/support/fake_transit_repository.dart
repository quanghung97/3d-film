import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/transit_feed.dart';
import 'package:lifelight/domain/transit/entities/western_equivalent_aspect_type.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';

import 'upcoming_transit_fixtures.dart';

/// Scripted stand-in for the transit feed, so Home's loading, empty, and
/// populated states are all reachable without a backend.
///
/// Test-only support double (`test/support/`), not part of the app's DI
/// graph: [TransitRepositoryImpl] is the sole production binding.
class FakeTransitRepository implements ITransitRepository {
  FakeTransitRepository({
    List<TransitEvent>? events,
    List<TransitAspect>? aspects,
    List<TransitEvent>? upcoming,
  }) : events = events ?? defaultEvents,
       aspects = aspects ?? defaultAspects,
       upcoming = upcoming ?? UpcomingTransitFixtures.transits;

  /// What the next [loadLatest] returns. Set to `[]` for the empty feed.
  List<TransitEvent> events;

  /// The aspect half of the same read.
  List<TransitAspect> aspects;

  /// Thrown instead of returning [events] when set, for the failure path.
  AppFailure? failure;

  /// Completes before the load resolves when set, so a test can assert what
  /// Home renders while the request is still in flight.
  Future<void>? pendingLoad;

  int loadCallCount = 0;
  AstrologyMode? lastRequestedMode;

  /// What the next [loadUpcoming] returns. Set to `[]` for a quiet window.
  List<TransitEvent> upcoming;

  /// Thrown instead of returning [upcoming] when set, for the failure path.
  AppFailure? upcomingFailure;

  /// Completes before [loadUpcoming] resolves when set, so a test can assert
  /// what the orbit renders while the request is still in flight.
  Future<void>? pendingUpcoming;

  int upcomingCallCount = 0;
  final upcomingLanguages = <String>[];

  static final defaultEvents = <TransitEvent>[
    TransitEvent(
      id: 'evt-moon',
      planet: AstrologyPlanet.moon,
      type: TransitEventType.nakshatraChange,
      sign: ZodiacSign.taurus,
      nakshatra: 'Rohini',
      occursAt: DateTime(2026, 9, 21, 9),
    ),
    TransitEvent(
      id: 'evt-sun',
      planet: AstrologyPlanet.sun,
      type: TransitEventType.signChange,
      sign: ZodiacSign.virgo,
      nakshatra: 'Hasta',
      occursAt: DateTime(2026, 9, 21, 6),
    ),
  ];

  /// Two aspects covering what the cards must get right: a 7th-house Drishti
  /// (OPPOSITION in western wording), and a 3rd-house one whose English
  /// ordinal is "3rd" — naive interpolation would render "3th".
  static final defaultAspects = <TransitAspect>[
    TransitAspect(
      pairKey: 'Moon:Mercury:7th House',
      aspectingPlanet: AstrologyPlanet.moon,
      aspectedPlanet: AstrologyPlanet.mercury,
      aspectingSign: ZodiacSign.aries,
      aspectedSign: ZodiacSign.libra,
      aspectHouse: 7,
      westernEquivalentAspectType: WesternEquivalentAspectType.opposition,
      aspectingRetrograde: false,
      aspectedRetrograde: false,
      entryAt: DateTime(2026, 9, 21, 7, 56),
      exactAt: DateTime(2026, 9, 21, 9, 50),
      exitAt: DateTime(2026, 9, 21, 11, 45),
    ),
    TransitAspect(
      pairKey: 'Mars:Venus:3rd House',
      aspectingPlanet: AstrologyPlanet.mars,
      aspectedPlanet: AstrologyPlanet.venus,
      aspectingSign: ZodiacSign.aries,
      aspectedSign: ZodiacSign.gemini,
      aspectHouse: 3,
      westernEquivalentAspectType: WesternEquivalentAspectType.sextile,
      aspectingRetrograde: false,
      aspectedRetrograde: true,
      entryAt: DateTime(2026, 9, 21, 12),
      exactAt: DateTime(2026, 9, 21, 13, 42),
      exitAt: DateTime(2026, 9, 21, 15),
    ),
  ];

  static final saturnMoonAspectDescription =
      '''
## Sao Thổ đang tác động đến Mặt Trăng

**Sao Thổ** đang tạo một góc chiếu đến **Mặt Trăng natal** của bạn tại **Nhà 3**.

> Đây là giai đoạn dễ khiến suy nghĩ trở nên nghiêm túc hơn, chậm hơn và có xu hướng tự kiểm điểm nhiều hơn bình thường.

### Luận giải

Mặt Trăng đại diện cho **cảm xúc, phản ứng bản năng và cảm giác an toàn**, trong khi Sao Thổ mang năng lượng của **kỷ luật, giới hạn và trách nhiệm**.

Khi hai nguồn năng lượng này tương tác, bạn có thể cảm thấy:

- Khó diễn đạt cảm xúc một cách tự nhiên.
- Có xu hướng suy nghĩ nhiều trước khi nói.
- Trách nhiệm liên quan đến học tập, giao tiếp hoặc người thân trở nên rõ ràng hơn.
- Một số cuộc trò chuyện có thể khiến bạn phải nhìn lại cách mình phản ứng về mặt cảm xúc.

### Trong lĩnh vực giao tiếp

Vì transit này diễn ra tại **Nhà 3**, trọng tâm có thể rơi vào:

- giao tiếp hằng ngày;
- học tập và xử lý thông tin;
- anh chị em hoặc những người ở gần;
- các chuyến đi ngắn;
- cách bạn diễn đạt suy nghĩ và cảm xúc.

Bạn có thể thấy mình ít muốn nói hơn, nhưng những điều được nói ra trong giai đoạn này thường có trọng lượng hơn.

### Góc nhìn Vệ Đà

Trong cách đọc Vệ Đà, đây là một **Drishti của Sao Thổ lên Mặt Trăng**.

**Tương đương phương Tây:** góc vuông${'  '}
**Nguồn góc chiếu:** Parashara Drishti${'  '}
**Thời điểm chính xác:** 29/09/2026, 14:35

> Tên góc chiếu phương Tây ở đây chỉ là cách quy đổi để dễ hình dung, không phải góc được tính trực tiếp từ kinh độ hoàng đạo.

### Gợi ý chiêm nghiệm

Thay vì cố ép mình phải phản ứng ngay, hãy cho bản thân thêm thời gian để:

1. Quan sát cảm xúc trước khi hành động.
2. Viết ra điều bạn đang nghĩ nếu khó diễn đạt bằng lời.
3. Phân biệt giữa **trách nhiệm thực tế** và **áp lực do chính mình tạo ra**.
4. Tránh đưa ra kết luận lớn khi tâm trạng đang nặng nề.

**Câu hỏi để tự nhìn lại:**${'  '}
Điều gì trong cách bạn giao tiếp hiện tại cần thêm sự rõ ràng, kiên nhẫn hoặc giới hạn?
'''
          .trim();

  static final saturnMoonAspect = TransitAspect(
    pairKey: 'Saturn:Moon:3rd House',
    aspectingPlanet: AstrologyPlanet.saturn,
    aspectedPlanet: AstrologyPlanet.moon,
    aspectingSign: ZodiacSign.capricorn,
    aspectedSign: ZodiacSign.aries,
    aspectHouse: 3,
    westernEquivalentAspectType: WesternEquivalentAspectType.square,
    aspectingRetrograde: false,
    aspectedRetrograde: false,
    entryAt: DateTime(2026, 9, 29, 13, 35),
    exactAt: DateTime(2026, 9, 29, 14, 35),
    exitAt: DateTime(2026, 9, 29, 15, 35),
    description: saturnMoonAspectDescription,
  );

  @override
  Future<TransitFeed> loadLatest(AstrologyMode mode) async {
    loadCallCount++;
    lastRequestedMode = mode;
    if (pendingLoad != null) await pendingLoad;
    final failure = this.failure;
    if (failure != null) throw failure;
    return TransitFeed(events: events, aspects: aspects);
  }

  @override
  Future<List<TransitEvent>> loadUpcoming({
    required String languageCode,
  }) async {
    upcomingCallCount++;
    upcomingLanguages.add(languageCode);
    if (pendingUpcoming != null) await pendingUpcoming;
    final failure = upcomingFailure;
    if (failure != null) throw failure;
    return upcoming;
  }
}
