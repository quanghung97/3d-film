import 'package:isar_community/isar.dart';

part 'conversation_cache_record.isar.dart';

/// Embedded message row stored inside one bounded Conversation record.
@embedded
class ConversationCacheMessageRecord {
  /// Backend message identifier.
  String messageId = '';

  /// Wire role name; names are persisted instead of enum ordinals.
  String role = '';

  /// Versioned authenticated-encryption envelope for message content.
  String content = '';

  /// Wire lifecycle status name.
  String status = '';

  /// Authoritative completion flag.
  bool isComplete = false;

  /// Optional backend failure code.
  String? failureCode;

  /// Optional parent user message identifier.
  String? replyToMessageId;

  /// Optional idempotency key for a user message.
  String? clientMessageId;

  /// Server-created message timestamp.
  DateTime? createdAt;

  /// Last durable stream sequence represented by the row.
  int latestEventSequence = 0;

  /// Encrypted envelope for the passage a user message quotes, if any.
  String? quote;
}

/// Accepted command seed stored only until the first authoritative snapshot.
@embedded
class ConversationAcceptedSeedRecord {
  /// Backend conversation identifier.
  String conversationId = '';

  /// Backend user-message identifier.
  String userMessageId = '';

  /// Backend assistant-message identifier.
  String assistantMessageId = '';

  /// Client id used for idempotency reconciliation.
  String clientMessageId = '';

  /// Versioned authenticated-encryption envelope for submitted user content.
  String userMessage = '';

  /// Wire generation status name.
  String generationStatus = '';

  /// Accepted response watermark.
  int latestEventSequence = 0;

  /// Encrypted envelope for the passage the submitted question quotes.
  String? userQuote;
}

/// One owner-scoped Conversation cache collection record.
@collection
class ConversationCacheRecord {
  /// Local Isar identifier.
  Id id = Isar.autoIncrement;

  /// Authenticated owner boundary.
  @Index(unique: true, composite: [CompositeIndex('conversationId')])
  String ownerUserId = '';

  /// Stable backend conversation identifier.
  String conversationId = '';

  /// Encrypted cached title, nullable before detail is fetched.
  String? summaryTitle;

  /// Encrypted cached latest message preview.
  String? summaryPreview;

  /// Wire generation status for the cached summary.
  String? summaryGenerationStatus;

  /// Whether the latest reply was unread when cached.
  bool? summaryHasUnreadReply;

  /// Latest activity timestamp used for owner eviction order.
  @Index()
  DateTime? lastMessageAt;

  /// Conversation creation timestamp.
  DateTime? createdAt;

  /// Whether summary fields form a complete cached summary.
  bool hasSummary = false;

  /// Whether detail settings and metadata have been fetched authoritatively.
  bool hasDetail = false;

  /// Server-owned conversation mode.
  String? detailMode;

  /// Server-owned assistant persona identifier.
  String? detailPersonaId;

  /// First-turn language.
  String? detailLanguage;

  /// Optional first-turn latitude.
  double? detailCurrentLatitude;

  /// Optional first-turn longitude.
  double? detailCurrentLongitude;

  /// Last-read timestamp from detail.
  DateTime? detailLastReadAt;

  /// Event id of the Home transit the conversation was started from.
  String? detailTransitEventId;

  /// Headline of that transit as the user saw it.
  String? detailTransitTitle;

  /// Wire spelling of the transiting body, e.g. `Mars`.
  String? detailTransitPlanet;

  /// When the transit happens.
  DateTime? detailTransitOccursAt;

  /// The transit's reading, as Markdown.
  String? detailTransitDescription;

  /// Opaque cursor for the next older page.
  String? olderCursor;

  /// Whether an older message page remains available.
  bool hasOlderMessages = false;

  /// Newest server-backed messages in chronological order.
  List<ConversationCacheMessageRecord> messages = [];

  /// Optional accepted command seed awaiting reconciliation.
  ConversationAcceptedSeedRecord? acceptedSeed;

  /// Local write timestamp, never used as a message creation timestamp.
  DateTime updatedAt = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
}
