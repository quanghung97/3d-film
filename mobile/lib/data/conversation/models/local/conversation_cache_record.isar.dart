// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_cache_record.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetConversationCacheRecordCollection on Isar {
  IsarCollection<ConversationCacheRecord> get conversationCacheRecords =>
      this.collection();
}

const ConversationCacheRecordSchema = CollectionSchema(
  name: r'ConversationCacheRecord',
  id: -3553400848569731122,
  properties: {
    r'acceptedSeed': PropertySchema(
      id: 0,
      name: r'acceptedSeed',
      type: IsarType.object,
      target: r'ConversationAcceptedSeedRecord',
    ),
    r'conversationId': PropertySchema(
      id: 1,
      name: r'conversationId',
      type: IsarType.string,
    ),
    r'createdAt': PropertySchema(
      id: 2,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'detailCurrentLatitude': PropertySchema(
      id: 3,
      name: r'detailCurrentLatitude',
      type: IsarType.double,
    ),
    r'detailCurrentLongitude': PropertySchema(
      id: 4,
      name: r'detailCurrentLongitude',
      type: IsarType.double,
    ),
    r'detailLanguage': PropertySchema(
      id: 5,
      name: r'detailLanguage',
      type: IsarType.string,
    ),
    r'detailLastReadAt': PropertySchema(
      id: 6,
      name: r'detailLastReadAt',
      type: IsarType.dateTime,
    ),
    r'detailMode': PropertySchema(
      id: 7,
      name: r'detailMode',
      type: IsarType.string,
    ),
    r'detailPersonaId': PropertySchema(
      id: 8,
      name: r'detailPersonaId',
      type: IsarType.string,
    ),
    r'detailTransitDescription': PropertySchema(
      id: 9,
      name: r'detailTransitDescription',
      type: IsarType.string,
    ),
    r'detailTransitEventId': PropertySchema(
      id: 10,
      name: r'detailTransitEventId',
      type: IsarType.string,
    ),
    r'detailTransitOccursAt': PropertySchema(
      id: 11,
      name: r'detailTransitOccursAt',
      type: IsarType.dateTime,
    ),
    r'detailTransitPlanet': PropertySchema(
      id: 12,
      name: r'detailTransitPlanet',
      type: IsarType.string,
    ),
    r'detailTransitTitle': PropertySchema(
      id: 13,
      name: r'detailTransitTitle',
      type: IsarType.string,
    ),
    r'hasDetail': PropertySchema(
      id: 14,
      name: r'hasDetail',
      type: IsarType.bool,
    ),
    r'hasOlderMessages': PropertySchema(
      id: 15,
      name: r'hasOlderMessages',
      type: IsarType.bool,
    ),
    r'hasSummary': PropertySchema(
      id: 16,
      name: r'hasSummary',
      type: IsarType.bool,
    ),
    r'lastMessageAt': PropertySchema(
      id: 17,
      name: r'lastMessageAt',
      type: IsarType.dateTime,
    ),
    r'messages': PropertySchema(
      id: 18,
      name: r'messages',
      type: IsarType.objectList,
      target: r'ConversationCacheMessageRecord',
    ),
    r'olderCursor': PropertySchema(
      id: 19,
      name: r'olderCursor',
      type: IsarType.string,
    ),
    r'ownerUserId': PropertySchema(
      id: 20,
      name: r'ownerUserId',
      type: IsarType.string,
    ),
    r'summaryGenerationStatus': PropertySchema(
      id: 21,
      name: r'summaryGenerationStatus',
      type: IsarType.string,
    ),
    r'summaryHasUnreadReply': PropertySchema(
      id: 22,
      name: r'summaryHasUnreadReply',
      type: IsarType.bool,
    ),
    r'summaryPreview': PropertySchema(
      id: 23,
      name: r'summaryPreview',
      type: IsarType.string,
    ),
    r'summaryTitle': PropertySchema(
      id: 24,
      name: r'summaryTitle',
      type: IsarType.string,
    ),
    r'updatedAt': PropertySchema(
      id: 25,
      name: r'updatedAt',
      type: IsarType.dateTime,
    ),
  },
  estimateSize: _conversationCacheRecordEstimateSize,
  serialize: _conversationCacheRecordSerialize,
  deserialize: _conversationCacheRecordDeserialize,
  deserializeProp: _conversationCacheRecordDeserializeProp,
  idName: r'id',
  indexes: {
    r'ownerUserId_conversationId': IndexSchema(
      id: -1557975782428397721,
      name: r'ownerUserId_conversationId',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'ownerUserId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
        IndexPropertySchema(
          name: r'conversationId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
    r'lastMessageAt': IndexSchema(
      id: -4158431681644325911,
      name: r'lastMessageAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'lastMessageAt',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {
    r'ConversationCacheMessageRecord': ConversationCacheMessageRecordSchema,
    r'ConversationAcceptedSeedRecord': ConversationAcceptedSeedRecordSchema,
  },
  getId: _conversationCacheRecordGetId,
  getLinks: _conversationCacheRecordGetLinks,
  attach: _conversationCacheRecordAttach,
  version: '3.3.2',
);

int _conversationCacheRecordEstimateSize(
  ConversationCacheRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.acceptedSeed;
    if (value != null) {
      bytesCount +=
          3 +
          ConversationAcceptedSeedRecordSchema.estimateSize(
            value,
            allOffsets[ConversationAcceptedSeedRecord]!,
            allOffsets,
          );
    }
  }
  bytesCount += 3 + object.conversationId.length * 3;
  {
    final value = object.detailLanguage;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.detailMode;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.detailPersonaId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.detailTransitDescription;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.detailTransitEventId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.detailTransitPlanet;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.detailTransitTitle;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.messages.length * 3;
  {
    final offsets = allOffsets[ConversationCacheMessageRecord]!;
    for (var i = 0; i < object.messages.length; i++) {
      final value = object.messages[i];
      bytesCount += ConversationCacheMessageRecordSchema.estimateSize(
        value,
        offsets,
        allOffsets,
      );
    }
  }
  {
    final value = object.olderCursor;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.ownerUserId.length * 3;
  {
    final value = object.summaryGenerationStatus;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.summaryPreview;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.summaryTitle;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _conversationCacheRecordSerialize(
  ConversationCacheRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeObject<ConversationAcceptedSeedRecord>(
    offsets[0],
    allOffsets,
    ConversationAcceptedSeedRecordSchema.serialize,
    object.acceptedSeed,
  );
  writer.writeString(offsets[1], object.conversationId);
  writer.writeDateTime(offsets[2], object.createdAt);
  writer.writeDouble(offsets[3], object.detailCurrentLatitude);
  writer.writeDouble(offsets[4], object.detailCurrentLongitude);
  writer.writeString(offsets[5], object.detailLanguage);
  writer.writeDateTime(offsets[6], object.detailLastReadAt);
  writer.writeString(offsets[7], object.detailMode);
  writer.writeString(offsets[8], object.detailPersonaId);
  writer.writeString(offsets[9], object.detailTransitDescription);
  writer.writeString(offsets[10], object.detailTransitEventId);
  writer.writeDateTime(offsets[11], object.detailTransitOccursAt);
  writer.writeString(offsets[12], object.detailTransitPlanet);
  writer.writeString(offsets[13], object.detailTransitTitle);
  writer.writeBool(offsets[14], object.hasDetail);
  writer.writeBool(offsets[15], object.hasOlderMessages);
  writer.writeBool(offsets[16], object.hasSummary);
  writer.writeDateTime(offsets[17], object.lastMessageAt);
  writer.writeObjectList<ConversationCacheMessageRecord>(
    offsets[18],
    allOffsets,
    ConversationCacheMessageRecordSchema.serialize,
    object.messages,
  );
  writer.writeString(offsets[19], object.olderCursor);
  writer.writeString(offsets[20], object.ownerUserId);
  writer.writeString(offsets[21], object.summaryGenerationStatus);
  writer.writeBool(offsets[22], object.summaryHasUnreadReply);
  writer.writeString(offsets[23], object.summaryPreview);
  writer.writeString(offsets[24], object.summaryTitle);
  writer.writeDateTime(offsets[25], object.updatedAt);
}

ConversationCacheRecord _conversationCacheRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ConversationCacheRecord();
  object.acceptedSeed = reader.readObjectOrNull<ConversationAcceptedSeedRecord>(
    offsets[0],
    ConversationAcceptedSeedRecordSchema.deserialize,
    allOffsets,
  );
  object.conversationId = reader.readString(offsets[1]);
  object.createdAt = reader.readDateTimeOrNull(offsets[2]);
  object.detailCurrentLatitude = reader.readDoubleOrNull(offsets[3]);
  object.detailCurrentLongitude = reader.readDoubleOrNull(offsets[4]);
  object.detailLanguage = reader.readStringOrNull(offsets[5]);
  object.detailLastReadAt = reader.readDateTimeOrNull(offsets[6]);
  object.detailMode = reader.readStringOrNull(offsets[7]);
  object.detailPersonaId = reader.readStringOrNull(offsets[8]);
  object.detailTransitDescription = reader.readStringOrNull(offsets[9]);
  object.detailTransitEventId = reader.readStringOrNull(offsets[10]);
  object.detailTransitOccursAt = reader.readDateTimeOrNull(offsets[11]);
  object.detailTransitPlanet = reader.readStringOrNull(offsets[12]);
  object.detailTransitTitle = reader.readStringOrNull(offsets[13]);
  object.hasDetail = reader.readBool(offsets[14]);
  object.hasOlderMessages = reader.readBool(offsets[15]);
  object.hasSummary = reader.readBool(offsets[16]);
  object.id = id;
  object.lastMessageAt = reader.readDateTimeOrNull(offsets[17]);
  object.messages =
      reader.readObjectList<ConversationCacheMessageRecord>(
        offsets[18],
        ConversationCacheMessageRecordSchema.deserialize,
        allOffsets,
        ConversationCacheMessageRecord(),
      ) ??
      [];
  object.olderCursor = reader.readStringOrNull(offsets[19]);
  object.ownerUserId = reader.readString(offsets[20]);
  object.summaryGenerationStatus = reader.readStringOrNull(offsets[21]);
  object.summaryHasUnreadReply = reader.readBoolOrNull(offsets[22]);
  object.summaryPreview = reader.readStringOrNull(offsets[23]);
  object.summaryTitle = reader.readStringOrNull(offsets[24]);
  object.updatedAt = reader.readDateTime(offsets[25]);
  return object;
}

P _conversationCacheRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readObjectOrNull<ConversationAcceptedSeedRecord>(
            offset,
            ConversationAcceptedSeedRecordSchema.deserialize,
            allOffsets,
          ))
          as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 3:
      return (reader.readDoubleOrNull(offset)) as P;
    case 4:
      return (reader.readDoubleOrNull(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    case 8:
      return (reader.readStringOrNull(offset)) as P;
    case 9:
      return (reader.readStringOrNull(offset)) as P;
    case 10:
      return (reader.readStringOrNull(offset)) as P;
    case 11:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 12:
      return (reader.readStringOrNull(offset)) as P;
    case 13:
      return (reader.readStringOrNull(offset)) as P;
    case 14:
      return (reader.readBool(offset)) as P;
    case 15:
      return (reader.readBool(offset)) as P;
    case 16:
      return (reader.readBool(offset)) as P;
    case 17:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 18:
      return (reader.readObjectList<ConversationCacheMessageRecord>(
                offset,
                ConversationCacheMessageRecordSchema.deserialize,
                allOffsets,
                ConversationCacheMessageRecord(),
              ) ??
              [])
          as P;
    case 19:
      return (reader.readStringOrNull(offset)) as P;
    case 20:
      return (reader.readString(offset)) as P;
    case 21:
      return (reader.readStringOrNull(offset)) as P;
    case 22:
      return (reader.readBoolOrNull(offset)) as P;
    case 23:
      return (reader.readStringOrNull(offset)) as P;
    case 24:
      return (reader.readStringOrNull(offset)) as P;
    case 25:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _conversationCacheRecordGetId(ConversationCacheRecord object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _conversationCacheRecordGetLinks(
  ConversationCacheRecord object,
) {
  return [];
}

void _conversationCacheRecordAttach(
  IsarCollection<dynamic> col,
  Id id,
  ConversationCacheRecord object,
) {
  object.id = id;
}

extension ConversationCacheRecordByIndex
    on IsarCollection<ConversationCacheRecord> {
  Future<ConversationCacheRecord?> getByOwnerUserIdConversationId(
    String ownerUserId,
    String conversationId,
  ) {
    return getByIndex(r'ownerUserId_conversationId', [
      ownerUserId,
      conversationId,
    ]);
  }

  ConversationCacheRecord? getByOwnerUserIdConversationIdSync(
    String ownerUserId,
    String conversationId,
  ) {
    return getByIndexSync(r'ownerUserId_conversationId', [
      ownerUserId,
      conversationId,
    ]);
  }

  Future<bool> deleteByOwnerUserIdConversationId(
    String ownerUserId,
    String conversationId,
  ) {
    return deleteByIndex(r'ownerUserId_conversationId', [
      ownerUserId,
      conversationId,
    ]);
  }

  bool deleteByOwnerUserIdConversationIdSync(
    String ownerUserId,
    String conversationId,
  ) {
    return deleteByIndexSync(r'ownerUserId_conversationId', [
      ownerUserId,
      conversationId,
    ]);
  }

  Future<List<ConversationCacheRecord?>> getAllByOwnerUserIdConversationId(
    List<String> ownerUserIdValues,
    List<String> conversationIdValues,
  ) {
    final len = ownerUserIdValues.length;
    assert(
      conversationIdValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([ownerUserIdValues[i], conversationIdValues[i]]);
    }

    return getAllByIndex(r'ownerUserId_conversationId', values);
  }

  List<ConversationCacheRecord?> getAllByOwnerUserIdConversationIdSync(
    List<String> ownerUserIdValues,
    List<String> conversationIdValues,
  ) {
    final len = ownerUserIdValues.length;
    assert(
      conversationIdValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([ownerUserIdValues[i], conversationIdValues[i]]);
    }

    return getAllByIndexSync(r'ownerUserId_conversationId', values);
  }

  Future<int> deleteAllByOwnerUserIdConversationId(
    List<String> ownerUserIdValues,
    List<String> conversationIdValues,
  ) {
    final len = ownerUserIdValues.length;
    assert(
      conversationIdValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([ownerUserIdValues[i], conversationIdValues[i]]);
    }

    return deleteAllByIndex(r'ownerUserId_conversationId', values);
  }

  int deleteAllByOwnerUserIdConversationIdSync(
    List<String> ownerUserIdValues,
    List<String> conversationIdValues,
  ) {
    final len = ownerUserIdValues.length;
    assert(
      conversationIdValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([ownerUserIdValues[i], conversationIdValues[i]]);
    }

    return deleteAllByIndexSync(r'ownerUserId_conversationId', values);
  }

  Future<Id> putByOwnerUserIdConversationId(ConversationCacheRecord object) {
    return putByIndex(r'ownerUserId_conversationId', object);
  }

  Id putByOwnerUserIdConversationIdSync(
    ConversationCacheRecord object, {
    bool saveLinks = true,
  }) {
    return putByIndexSync(
      r'ownerUserId_conversationId',
      object,
      saveLinks: saveLinks,
    );
  }

  Future<List<Id>> putAllByOwnerUserIdConversationId(
    List<ConversationCacheRecord> objects,
  ) {
    return putAllByIndex(r'ownerUserId_conversationId', objects);
  }

  List<Id> putAllByOwnerUserIdConversationIdSync(
    List<ConversationCacheRecord> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(
      r'ownerUserId_conversationId',
      objects,
      saveLinks: saveLinks,
    );
  }
}

extension ConversationCacheRecordQueryWhereSort
    on QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QWhere> {
  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterWhere>
  anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterWhere>
  anyLastMessageAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'lastMessageAt'),
      );
    });
  }
}

extension ConversationCacheRecordQueryWhere
    on
        QueryBuilder<
          ConversationCacheRecord,
          ConversationCacheRecord,
          QWhereClause
        > {
  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  ownerUserIdEqualToAnyConversationId(String ownerUserId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'ownerUserId_conversationId',
          value: [ownerUserId],
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  ownerUserIdNotEqualToAnyConversationId(String ownerUserId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_conversationId',
                lower: [],
                upper: [ownerUserId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_conversationId',
                lower: [ownerUserId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_conversationId',
                lower: [ownerUserId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_conversationId',
                lower: [],
                upper: [ownerUserId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  ownerUserIdConversationIdEqualTo(String ownerUserId, String conversationId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'ownerUserId_conversationId',
          value: [ownerUserId, conversationId],
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  ownerUserIdEqualToConversationIdNotEqualTo(
    String ownerUserId,
    String conversationId,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_conversationId',
                lower: [ownerUserId],
                upper: [ownerUserId, conversationId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_conversationId',
                lower: [ownerUserId, conversationId],
                includeLower: false,
                upper: [ownerUserId],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_conversationId',
                lower: [ownerUserId, conversationId],
                includeLower: false,
                upper: [ownerUserId],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_conversationId',
                lower: [ownerUserId],
                upper: [ownerUserId, conversationId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  lastMessageAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'lastMessageAt', value: [null]),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  lastMessageAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'lastMessageAt',
          lower: [null],
          includeLower: false,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  lastMessageAtEqualTo(DateTime? lastMessageAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'lastMessageAt',
          value: [lastMessageAt],
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  lastMessageAtNotEqualTo(DateTime? lastMessageAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'lastMessageAt',
                lower: [],
                upper: [lastMessageAt],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'lastMessageAt',
                lower: [lastMessageAt],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'lastMessageAt',
                lower: [lastMessageAt],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'lastMessageAt',
                lower: [],
                upper: [lastMessageAt],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  lastMessageAtGreaterThan(DateTime? lastMessageAt, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'lastMessageAt',
          lower: [lastMessageAt],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  lastMessageAtLessThan(DateTime? lastMessageAt, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'lastMessageAt',
          lower: [],
          upper: [lastMessageAt],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterWhereClause
  >
  lastMessageAtBetween(
    DateTime? lowerLastMessageAt,
    DateTime? upperLastMessageAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'lastMessageAt',
          lower: [lowerLastMessageAt],
          includeLower: includeLower,
          upper: [upperLastMessageAt],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension ConversationCacheRecordQueryFilter
    on
        QueryBuilder<
          ConversationCacheRecord,
          ConversationCacheRecord,
          QFilterCondition
        > {
  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  acceptedSeedIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'acceptedSeed'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  acceptedSeedIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'acceptedSeed'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  conversationIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'conversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  conversationIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'conversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  conversationIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'conversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  conversationIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'conversationId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  conversationIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'conversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  conversationIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'conversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  conversationIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'conversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  conversationIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'conversationId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  conversationIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'conversationId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  conversationIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'conversationId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  createdAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'createdAt'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  createdAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'createdAt'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  createdAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  createdAtGreaterThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  createdAtLessThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  createdAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'createdAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailCurrentLatitudeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'detailCurrentLatitude'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailCurrentLatitudeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'detailCurrentLatitude'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailCurrentLatitudeEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'detailCurrentLatitude',
          value: value,
          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailCurrentLatitudeGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'detailCurrentLatitude',
          value: value,
          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailCurrentLatitudeLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'detailCurrentLatitude',
          value: value,
          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailCurrentLatitudeBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'detailCurrentLatitude',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailCurrentLongitudeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'detailCurrentLongitude'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailCurrentLongitudeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'detailCurrentLongitude'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailCurrentLongitudeEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'detailCurrentLongitude',
          value: value,
          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailCurrentLongitudeGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'detailCurrentLongitude',
          value: value,
          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailCurrentLongitudeLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'detailCurrentLongitude',
          value: value,
          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailCurrentLongitudeBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'detailCurrentLongitude',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLanguageIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'detailLanguage'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLanguageIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'detailLanguage'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLanguageEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'detailLanguage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLanguageGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'detailLanguage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLanguageLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'detailLanguage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLanguageBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'detailLanguage',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLanguageStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'detailLanguage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLanguageEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'detailLanguage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLanguageContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'detailLanguage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLanguageMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'detailLanguage',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLanguageIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'detailLanguage', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLanguageIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'detailLanguage', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLastReadAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'detailLastReadAt'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLastReadAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'detailLastReadAt'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLastReadAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'detailLastReadAt', value: value),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLastReadAtGreaterThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'detailLastReadAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLastReadAtLessThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'detailLastReadAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailLastReadAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'detailLastReadAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailModeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'detailMode'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailModeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'detailMode'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailModeEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'detailMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailModeGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'detailMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailModeLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'detailMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailModeBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'detailMode',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailModeStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'detailMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailModeEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'detailMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailModeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'detailMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailModeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'detailMode',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailModeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'detailMode', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailModeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'detailMode', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailPersonaIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'detailPersonaId'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailPersonaIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'detailPersonaId'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailPersonaIdEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'detailPersonaId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailPersonaIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'detailPersonaId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailPersonaIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'detailPersonaId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailPersonaIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'detailPersonaId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailPersonaIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'detailPersonaId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailPersonaIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'detailPersonaId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailPersonaIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'detailPersonaId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailPersonaIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'detailPersonaId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailPersonaIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'detailPersonaId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailPersonaIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'detailPersonaId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitDescriptionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'detailTransitDescription'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitDescriptionIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'detailTransitDescription'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitDescriptionEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'detailTransitDescription',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitDescriptionGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'detailTransitDescription',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitDescriptionLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'detailTransitDescription',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitDescriptionBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'detailTransitDescription',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitDescriptionStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'detailTransitDescription',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitDescriptionEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'detailTransitDescription',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitDescriptionContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'detailTransitDescription',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitDescriptionMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'detailTransitDescription',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitDescriptionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'detailTransitDescription',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitDescriptionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'detailTransitDescription',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitEventIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'detailTransitEventId'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitEventIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'detailTransitEventId'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitEventIdEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'detailTransitEventId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitEventIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'detailTransitEventId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitEventIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'detailTransitEventId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitEventIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'detailTransitEventId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitEventIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'detailTransitEventId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitEventIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'detailTransitEventId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitEventIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'detailTransitEventId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitEventIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'detailTransitEventId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitEventIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'detailTransitEventId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitEventIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'detailTransitEventId',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitOccursAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'detailTransitOccursAt'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitOccursAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'detailTransitOccursAt'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitOccursAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'detailTransitOccursAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitOccursAtGreaterThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'detailTransitOccursAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitOccursAtLessThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'detailTransitOccursAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitOccursAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'detailTransitOccursAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitPlanetIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'detailTransitPlanet'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitPlanetIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'detailTransitPlanet'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitPlanetEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'detailTransitPlanet',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitPlanetGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'detailTransitPlanet',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitPlanetLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'detailTransitPlanet',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitPlanetBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'detailTransitPlanet',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitPlanetStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'detailTransitPlanet',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitPlanetEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'detailTransitPlanet',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitPlanetContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'detailTransitPlanet',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitPlanetMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'detailTransitPlanet',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitPlanetIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'detailTransitPlanet', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitPlanetIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'detailTransitPlanet',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitTitleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'detailTransitTitle'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitTitleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'detailTransitTitle'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitTitleEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'detailTransitTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitTitleGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'detailTransitTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitTitleLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'detailTransitTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitTitleBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'detailTransitTitle',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitTitleStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'detailTransitTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitTitleEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'detailTransitTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitTitleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'detailTransitTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitTitleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'detailTransitTitle',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitTitleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'detailTransitTitle', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  detailTransitTitleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'detailTransitTitle', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  hasDetailEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hasDetail', value: value),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  hasOlderMessagesEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hasOlderMessages', value: value),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  hasSummaryEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hasSummary', value: value),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  idGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  idLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  lastMessageAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'lastMessageAt'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  lastMessageAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lastMessageAt'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  lastMessageAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastMessageAt', value: value),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  lastMessageAtGreaterThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastMessageAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  lastMessageAtLessThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastMessageAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  lastMessageAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastMessageAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  messagesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'messages', length, true, length, true);
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  messagesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'messages', 0, true, 0, true);
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  messagesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'messages', 0, false, 999999, true);
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  messagesLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'messages', 0, true, length, include);
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  messagesLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'messages', length, include, 999999, true);
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  messagesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'messages',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  olderCursorIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'olderCursor'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  olderCursorIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'olderCursor'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  olderCursorEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'olderCursor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  olderCursorGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'olderCursor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  olderCursorLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'olderCursor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  olderCursorBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'olderCursor',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  olderCursorStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'olderCursor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  olderCursorEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'olderCursor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  olderCursorContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'olderCursor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  olderCursorMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'olderCursor',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  olderCursorIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'olderCursor', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  olderCursorIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'olderCursor', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  ownerUserIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'ownerUserId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  ownerUserIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ownerUserId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  ownerUserIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ownerUserId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  ownerUserIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ownerUserId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  ownerUserIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'ownerUserId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  ownerUserIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'ownerUserId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  ownerUserIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'ownerUserId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  ownerUserIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'ownerUserId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  ownerUserIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ownerUserId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  ownerUserIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'ownerUserId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryGenerationStatusIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'summaryGenerationStatus'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryGenerationStatusIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'summaryGenerationStatus'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryGenerationStatusEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'summaryGenerationStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryGenerationStatusGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'summaryGenerationStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryGenerationStatusLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'summaryGenerationStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryGenerationStatusBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'summaryGenerationStatus',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryGenerationStatusStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'summaryGenerationStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryGenerationStatusEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'summaryGenerationStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryGenerationStatusContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'summaryGenerationStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryGenerationStatusMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'summaryGenerationStatus',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryGenerationStatusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'summaryGenerationStatus',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryGenerationStatusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          property: r'summaryGenerationStatus',
          value: '',
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryHasUnreadReplyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'summaryHasUnreadReply'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryHasUnreadReplyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'summaryHasUnreadReply'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryHasUnreadReplyEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'summaryHasUnreadReply',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryPreviewIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'summaryPreview'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryPreviewIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'summaryPreview'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryPreviewEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'summaryPreview',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryPreviewGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'summaryPreview',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryPreviewLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'summaryPreview',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryPreviewBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'summaryPreview',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryPreviewStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'summaryPreview',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryPreviewEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'summaryPreview',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryPreviewContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'summaryPreview',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryPreviewMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'summaryPreview',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryPreviewIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'summaryPreview', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryPreviewIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'summaryPreview', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryTitleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'summaryTitle'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryTitleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'summaryTitle'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryTitleEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'summaryTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryTitleGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'summaryTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryTitleLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'summaryTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryTitleBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'summaryTitle',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryTitleStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'summaryTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryTitleEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'summaryTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryTitleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'summaryTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryTitleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'summaryTitle',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryTitleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'summaryTitle', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  summaryTitleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'summaryTitle', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  updatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'updatedAt', value: value),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  updatedAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'updatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  updatedAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'updatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  updatedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'updatedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension ConversationCacheRecordQueryObject
    on
        QueryBuilder<
          ConversationCacheRecord,
          ConversationCacheRecord,
          QFilterCondition
        > {
  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  acceptedSeed(FilterQuery<ConversationAcceptedSeedRecord> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'acceptedSeed');
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationCacheRecord,
    QAfterFilterCondition
  >
  messagesElement(FilterQuery<ConversationCacheMessageRecord> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'messages');
    });
  }
}

extension ConversationCacheRecordQueryLinks
    on
        QueryBuilder<
          ConversationCacheRecord,
          ConversationCacheRecord,
          QFilterCondition
        > {}

extension ConversationCacheRecordQuerySortBy
    on QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QSortBy> {
  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByConversationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'conversationId', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByConversationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'conversationId', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailCurrentLatitude() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailCurrentLatitude', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailCurrentLatitudeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailCurrentLatitude', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailCurrentLongitude() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailCurrentLongitude', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailCurrentLongitudeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailCurrentLongitude', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailLanguage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailLanguage', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailLanguageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailLanguage', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailLastReadAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailLastReadAt', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailLastReadAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailLastReadAt', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailMode', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailMode', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailPersonaId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailPersonaId', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailPersonaIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailPersonaId', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailTransitDescription() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitDescription', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailTransitDescriptionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitDescription', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailTransitEventId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitEventId', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailTransitEventIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitEventId', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailTransitOccursAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitOccursAt', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailTransitOccursAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitOccursAt', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailTransitPlanet() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitPlanet', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailTransitPlanetDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitPlanet', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailTransitTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitTitle', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByDetailTransitTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitTitle', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByHasDetail() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasDetail', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByHasDetailDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasDetail', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByHasOlderMessages() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasOlderMessages', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByHasOlderMessagesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasOlderMessages', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByHasSummary() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasSummary', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByHasSummaryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasSummary', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByLastMessageAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageAt', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByLastMessageAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageAt', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByOlderCursor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'olderCursor', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByOlderCursorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'olderCursor', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByOwnerUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUserId', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByOwnerUserIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUserId', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortBySummaryGenerationStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryGenerationStatus', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortBySummaryGenerationStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryGenerationStatus', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortBySummaryHasUnreadReply() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryHasUnreadReply', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortBySummaryHasUnreadReplyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryHasUnreadReply', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortBySummaryPreview() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryPreview', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortBySummaryPreviewDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryPreview', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortBySummaryTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryTitle', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortBySummaryTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryTitle', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension ConversationCacheRecordQuerySortThenBy
    on
        QueryBuilder<
          ConversationCacheRecord,
          ConversationCacheRecord,
          QSortThenBy
        > {
  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByConversationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'conversationId', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByConversationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'conversationId', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailCurrentLatitude() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailCurrentLatitude', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailCurrentLatitudeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailCurrentLatitude', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailCurrentLongitude() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailCurrentLongitude', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailCurrentLongitudeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailCurrentLongitude', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailLanguage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailLanguage', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailLanguageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailLanguage', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailLastReadAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailLastReadAt', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailLastReadAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailLastReadAt', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailMode', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailMode', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailPersonaId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailPersonaId', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailPersonaIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailPersonaId', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailTransitDescription() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitDescription', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailTransitDescriptionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitDescription', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailTransitEventId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitEventId', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailTransitEventIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitEventId', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailTransitOccursAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitOccursAt', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailTransitOccursAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitOccursAt', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailTransitPlanet() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitPlanet', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailTransitPlanetDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitPlanet', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailTransitTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitTitle', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByDetailTransitTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'detailTransitTitle', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByHasDetail() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasDetail', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByHasDetailDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasDetail', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByHasOlderMessages() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasOlderMessages', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByHasOlderMessagesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasOlderMessages', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByHasSummary() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasSummary', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByHasSummaryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasSummary', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByLastMessageAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageAt', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByLastMessageAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageAt', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByOlderCursor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'olderCursor', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByOlderCursorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'olderCursor', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByOwnerUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUserId', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByOwnerUserIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUserId', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenBySummaryGenerationStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryGenerationStatus', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenBySummaryGenerationStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryGenerationStatus', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenBySummaryHasUnreadReply() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryHasUnreadReply', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenBySummaryHasUnreadReplyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryHasUnreadReply', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenBySummaryPreview() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryPreview', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenBySummaryPreviewDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryPreview', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenBySummaryTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryTitle', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenBySummaryTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summaryTitle', Sort.desc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QAfterSortBy>
  thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension ConversationCacheRecordQueryWhereDistinct
    on
        QueryBuilder<
          ConversationCacheRecord,
          ConversationCacheRecord,
          QDistinct
        > {
  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByConversationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'conversationId',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByDetailCurrentLatitude() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'detailCurrentLatitude');
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByDetailCurrentLongitude() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'detailCurrentLongitude');
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByDetailLanguage({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'detailLanguage',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByDetailLastReadAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'detailLastReadAt');
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByDetailMode({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'detailMode', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByDetailPersonaId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'detailPersonaId',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByDetailTransitDescription({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'detailTransitDescription',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByDetailTransitEventId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'detailTransitEventId',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByDetailTransitOccursAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'detailTransitOccursAt');
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByDetailTransitPlanet({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'detailTransitPlanet',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByDetailTransitTitle({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'detailTransitTitle',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByHasDetail() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasDetail');
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByHasOlderMessages() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasOlderMessages');
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByHasSummary() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasSummary');
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByLastMessageAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastMessageAt');
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByOlderCursor({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'olderCursor', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByOwnerUserId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ownerUserId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctBySummaryGenerationStatus({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'summaryGenerationStatus',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctBySummaryHasUnreadReply() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'summaryHasUnreadReply');
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctBySummaryPreview({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'summaryPreview',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctBySummaryTitle({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'summaryTitle', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ConversationCacheRecord, ConversationCacheRecord, QDistinct>
  distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }
}

extension ConversationCacheRecordQueryProperty
    on
        QueryBuilder<
          ConversationCacheRecord,
          ConversationCacheRecord,
          QQueryProperty
        > {
  QueryBuilder<ConversationCacheRecord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    ConversationAcceptedSeedRecord?,
    QQueryOperations
  >
  acceptedSeedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'acceptedSeed');
    });
  }

  QueryBuilder<ConversationCacheRecord, String, QQueryOperations>
  conversationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'conversationId');
    });
  }

  QueryBuilder<ConversationCacheRecord, DateTime?, QQueryOperations>
  createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<ConversationCacheRecord, double?, QQueryOperations>
  detailCurrentLatitudeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'detailCurrentLatitude');
    });
  }

  QueryBuilder<ConversationCacheRecord, double?, QQueryOperations>
  detailCurrentLongitudeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'detailCurrentLongitude');
    });
  }

  QueryBuilder<ConversationCacheRecord, String?, QQueryOperations>
  detailLanguageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'detailLanguage');
    });
  }

  QueryBuilder<ConversationCacheRecord, DateTime?, QQueryOperations>
  detailLastReadAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'detailLastReadAt');
    });
  }

  QueryBuilder<ConversationCacheRecord, String?, QQueryOperations>
  detailModeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'detailMode');
    });
  }

  QueryBuilder<ConversationCacheRecord, String?, QQueryOperations>
  detailPersonaIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'detailPersonaId');
    });
  }

  QueryBuilder<ConversationCacheRecord, String?, QQueryOperations>
  detailTransitDescriptionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'detailTransitDescription');
    });
  }

  QueryBuilder<ConversationCacheRecord, String?, QQueryOperations>
  detailTransitEventIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'detailTransitEventId');
    });
  }

  QueryBuilder<ConversationCacheRecord, DateTime?, QQueryOperations>
  detailTransitOccursAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'detailTransitOccursAt');
    });
  }

  QueryBuilder<ConversationCacheRecord, String?, QQueryOperations>
  detailTransitPlanetProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'detailTransitPlanet');
    });
  }

  QueryBuilder<ConversationCacheRecord, String?, QQueryOperations>
  detailTransitTitleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'detailTransitTitle');
    });
  }

  QueryBuilder<ConversationCacheRecord, bool, QQueryOperations>
  hasDetailProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasDetail');
    });
  }

  QueryBuilder<ConversationCacheRecord, bool, QQueryOperations>
  hasOlderMessagesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasOlderMessages');
    });
  }

  QueryBuilder<ConversationCacheRecord, bool, QQueryOperations>
  hasSummaryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasSummary');
    });
  }

  QueryBuilder<ConversationCacheRecord, DateTime?, QQueryOperations>
  lastMessageAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastMessageAt');
    });
  }

  QueryBuilder<
    ConversationCacheRecord,
    List<ConversationCacheMessageRecord>,
    QQueryOperations
  >
  messagesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'messages');
    });
  }

  QueryBuilder<ConversationCacheRecord, String?, QQueryOperations>
  olderCursorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'olderCursor');
    });
  }

  QueryBuilder<ConversationCacheRecord, String, QQueryOperations>
  ownerUserIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ownerUserId');
    });
  }

  QueryBuilder<ConversationCacheRecord, String?, QQueryOperations>
  summaryGenerationStatusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'summaryGenerationStatus');
    });
  }

  QueryBuilder<ConversationCacheRecord, bool?, QQueryOperations>
  summaryHasUnreadReplyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'summaryHasUnreadReply');
    });
  }

  QueryBuilder<ConversationCacheRecord, String?, QQueryOperations>
  summaryPreviewProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'summaryPreview');
    });
  }

  QueryBuilder<ConversationCacheRecord, String?, QQueryOperations>
  summaryTitleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'summaryTitle');
    });
  }

  QueryBuilder<ConversationCacheRecord, DateTime, QQueryOperations>
  updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }
}

// **************************************************************************
// IsarEmbeddedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const ConversationCacheMessageRecordSchema = Schema(
  name: r'ConversationCacheMessageRecord',
  id: -2780306400036529702,
  properties: {
    r'clientMessageId': PropertySchema(
      id: 0,
      name: r'clientMessageId',
      type: IsarType.string,
    ),
    r'content': PropertySchema(id: 1, name: r'content', type: IsarType.string),
    r'createdAt': PropertySchema(
      id: 2,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'failureCode': PropertySchema(
      id: 3,
      name: r'failureCode',
      type: IsarType.string,
    ),
    r'isComplete': PropertySchema(
      id: 4,
      name: r'isComplete',
      type: IsarType.bool,
    ),
    r'latestEventSequence': PropertySchema(
      id: 5,
      name: r'latestEventSequence',
      type: IsarType.long,
    ),
    r'messageId': PropertySchema(
      id: 6,
      name: r'messageId',
      type: IsarType.string,
    ),
    r'quote': PropertySchema(id: 7, name: r'quote', type: IsarType.string),
    r'replyToMessageId': PropertySchema(
      id: 8,
      name: r'replyToMessageId',
      type: IsarType.string,
    ),
    r'role': PropertySchema(id: 9, name: r'role', type: IsarType.string),
    r'status': PropertySchema(id: 10, name: r'status', type: IsarType.string),
  },
  estimateSize: _conversationCacheMessageRecordEstimateSize,
  serialize: _conversationCacheMessageRecordSerialize,
  deserialize: _conversationCacheMessageRecordDeserialize,
  deserializeProp: _conversationCacheMessageRecordDeserializeProp,
);

int _conversationCacheMessageRecordEstimateSize(
  ConversationCacheMessageRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.clientMessageId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.content.length * 3;
  {
    final value = object.failureCode;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.messageId.length * 3;
  {
    final value = object.quote;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.replyToMessageId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.role.length * 3;
  bytesCount += 3 + object.status.length * 3;
  return bytesCount;
}

void _conversationCacheMessageRecordSerialize(
  ConversationCacheMessageRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.clientMessageId);
  writer.writeString(offsets[1], object.content);
  writer.writeDateTime(offsets[2], object.createdAt);
  writer.writeString(offsets[3], object.failureCode);
  writer.writeBool(offsets[4], object.isComplete);
  writer.writeLong(offsets[5], object.latestEventSequence);
  writer.writeString(offsets[6], object.messageId);
  writer.writeString(offsets[7], object.quote);
  writer.writeString(offsets[8], object.replyToMessageId);
  writer.writeString(offsets[9], object.role);
  writer.writeString(offsets[10], object.status);
}

ConversationCacheMessageRecord _conversationCacheMessageRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ConversationCacheMessageRecord();
  object.clientMessageId = reader.readStringOrNull(offsets[0]);
  object.content = reader.readString(offsets[1]);
  object.createdAt = reader.readDateTimeOrNull(offsets[2]);
  object.failureCode = reader.readStringOrNull(offsets[3]);
  object.isComplete = reader.readBool(offsets[4]);
  object.latestEventSequence = reader.readLong(offsets[5]);
  object.messageId = reader.readString(offsets[6]);
  object.quote = reader.readStringOrNull(offsets[7]);
  object.replyToMessageId = reader.readStringOrNull(offsets[8]);
  object.role = reader.readString(offsets[9]);
  object.status = reader.readString(offsets[10]);
  return object;
}

P _conversationCacheMessageRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readBool(offset)) as P;
    case 5:
      return (reader.readLong(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    case 8:
      return (reader.readStringOrNull(offset)) as P;
    case 9:
      return (reader.readString(offset)) as P;
    case 10:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension ConversationCacheMessageRecordQueryFilter
    on
        QueryBuilder<
          ConversationCacheMessageRecord,
          ConversationCacheMessageRecord,
          QFilterCondition
        > {
  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  clientMessageIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'clientMessageId'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  clientMessageIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'clientMessageId'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  clientMessageIdEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'clientMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  clientMessageIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'clientMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  clientMessageIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'clientMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  clientMessageIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'clientMessageId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  clientMessageIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'clientMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  clientMessageIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'clientMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  clientMessageIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'clientMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  clientMessageIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'clientMessageId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  clientMessageIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'clientMessageId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  clientMessageIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'clientMessageId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  contentEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'content',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  contentGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'content',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  contentLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'content',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  contentBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'content',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  contentStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'content',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  contentEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'content',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  contentContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'content',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  contentMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'content',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  contentIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'content', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  contentIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'content', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  createdAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'createdAt'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  createdAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'createdAt'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  createdAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  createdAtGreaterThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  createdAtLessThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  createdAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'createdAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  failureCodeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'failureCode'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  failureCodeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'failureCode'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  failureCodeEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'failureCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  failureCodeGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'failureCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  failureCodeLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'failureCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  failureCodeBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'failureCode',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  failureCodeStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'failureCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  failureCodeEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'failureCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  failureCodeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'failureCode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  failureCodeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'failureCode',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  failureCodeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'failureCode', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  failureCodeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'failureCode', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  isCompleteEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isComplete', value: value),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  latestEventSequenceEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'latestEventSequence', value: value),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  latestEventSequenceGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'latestEventSequence',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  latestEventSequenceLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'latestEventSequence',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  latestEventSequenceBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'latestEventSequence',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  messageIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'messageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  messageIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'messageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  messageIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'messageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  messageIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'messageId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  messageIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'messageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  messageIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'messageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  messageIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'messageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  messageIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'messageId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  messageIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'messageId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  messageIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'messageId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  quoteIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'quote'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  quoteIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'quote'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  quoteEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'quote',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  quoteGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'quote',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  quoteLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'quote',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  quoteBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'quote',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  quoteStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'quote',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  quoteEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'quote',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  quoteContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'quote',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  quoteMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'quote',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  quoteIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'quote', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  quoteIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'quote', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  replyToMessageIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'replyToMessageId'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  replyToMessageIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'replyToMessageId'),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  replyToMessageIdEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'replyToMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  replyToMessageIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'replyToMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  replyToMessageIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'replyToMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  replyToMessageIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'replyToMessageId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  replyToMessageIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'replyToMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  replyToMessageIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'replyToMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  replyToMessageIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'replyToMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  replyToMessageIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'replyToMessageId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  replyToMessageIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'replyToMessageId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  replyToMessageIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'replyToMessageId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  roleEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'role',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  roleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'role',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  roleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'role',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  roleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'role',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  roleStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'role',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  roleEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'role',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  roleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'role',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  roleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'role',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  roleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'role', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  roleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'role', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  statusEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  statusGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  statusLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  statusBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'status',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  statusStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  statusEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  statusContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'status',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  statusMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'status',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  statusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'status', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationCacheMessageRecord,
    ConversationCacheMessageRecord,
    QAfterFilterCondition
  >
  statusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'status', value: ''),
      );
    });
  }
}

extension ConversationCacheMessageRecordQueryObject
    on
        QueryBuilder<
          ConversationCacheMessageRecord,
          ConversationCacheMessageRecord,
          QFilterCondition
        > {}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const ConversationAcceptedSeedRecordSchema = Schema(
  name: r'ConversationAcceptedSeedRecord',
  id: -2938248255471096839,
  properties: {
    r'assistantMessageId': PropertySchema(
      id: 0,
      name: r'assistantMessageId',
      type: IsarType.string,
    ),
    r'clientMessageId': PropertySchema(
      id: 1,
      name: r'clientMessageId',
      type: IsarType.string,
    ),
    r'conversationId': PropertySchema(
      id: 2,
      name: r'conversationId',
      type: IsarType.string,
    ),
    r'generationStatus': PropertySchema(
      id: 3,
      name: r'generationStatus',
      type: IsarType.string,
    ),
    r'latestEventSequence': PropertySchema(
      id: 4,
      name: r'latestEventSequence',
      type: IsarType.long,
    ),
    r'userMessage': PropertySchema(
      id: 5,
      name: r'userMessage',
      type: IsarType.string,
    ),
    r'userMessageId': PropertySchema(
      id: 6,
      name: r'userMessageId',
      type: IsarType.string,
    ),
    r'userQuote': PropertySchema(
      id: 7,
      name: r'userQuote',
      type: IsarType.string,
    ),
  },
  estimateSize: _conversationAcceptedSeedRecordEstimateSize,
  serialize: _conversationAcceptedSeedRecordSerialize,
  deserialize: _conversationAcceptedSeedRecordDeserialize,
  deserializeProp: _conversationAcceptedSeedRecordDeserializeProp,
);

int _conversationAcceptedSeedRecordEstimateSize(
  ConversationAcceptedSeedRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.assistantMessageId.length * 3;
  bytesCount += 3 + object.clientMessageId.length * 3;
  bytesCount += 3 + object.conversationId.length * 3;
  bytesCount += 3 + object.generationStatus.length * 3;
  bytesCount += 3 + object.userMessage.length * 3;
  bytesCount += 3 + object.userMessageId.length * 3;
  {
    final value = object.userQuote;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _conversationAcceptedSeedRecordSerialize(
  ConversationAcceptedSeedRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.assistantMessageId);
  writer.writeString(offsets[1], object.clientMessageId);
  writer.writeString(offsets[2], object.conversationId);
  writer.writeString(offsets[3], object.generationStatus);
  writer.writeLong(offsets[4], object.latestEventSequence);
  writer.writeString(offsets[5], object.userMessage);
  writer.writeString(offsets[6], object.userMessageId);
  writer.writeString(offsets[7], object.userQuote);
}

ConversationAcceptedSeedRecord _conversationAcceptedSeedRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ConversationAcceptedSeedRecord();
  object.assistantMessageId = reader.readString(offsets[0]);
  object.clientMessageId = reader.readString(offsets[1]);
  object.conversationId = reader.readString(offsets[2]);
  object.generationStatus = reader.readString(offsets[3]);
  object.latestEventSequence = reader.readLong(offsets[4]);
  object.userMessage = reader.readString(offsets[5]);
  object.userMessageId = reader.readString(offsets[6]);
  object.userQuote = reader.readStringOrNull(offsets[7]);
  return object;
}

P _conversationAcceptedSeedRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension ConversationAcceptedSeedRecordQueryFilter
    on
        QueryBuilder<
          ConversationAcceptedSeedRecord,
          ConversationAcceptedSeedRecord,
          QFilterCondition
        > {
  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  assistantMessageIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'assistantMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  assistantMessageIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'assistantMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  assistantMessageIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'assistantMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  assistantMessageIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'assistantMessageId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  assistantMessageIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'assistantMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  assistantMessageIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'assistantMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  assistantMessageIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'assistantMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  assistantMessageIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'assistantMessageId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  assistantMessageIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'assistantMessageId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  assistantMessageIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'assistantMessageId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  clientMessageIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'clientMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  clientMessageIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'clientMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  clientMessageIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'clientMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  clientMessageIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'clientMessageId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  clientMessageIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'clientMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  clientMessageIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'clientMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  clientMessageIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'clientMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  clientMessageIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'clientMessageId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  clientMessageIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'clientMessageId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  clientMessageIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'clientMessageId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  conversationIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'conversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  conversationIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'conversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  conversationIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'conversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  conversationIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'conversationId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  conversationIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'conversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  conversationIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'conversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  conversationIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'conversationId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  conversationIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'conversationId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  conversationIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'conversationId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  conversationIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'conversationId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  generationStatusEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'generationStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  generationStatusGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'generationStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  generationStatusLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'generationStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  generationStatusBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'generationStatus',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  generationStatusStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'generationStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  generationStatusEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'generationStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  generationStatusContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'generationStatus',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  generationStatusMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'generationStatus',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  generationStatusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'generationStatus', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  generationStatusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'generationStatus', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  latestEventSequenceEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'latestEventSequence', value: value),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  latestEventSequenceGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'latestEventSequence',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  latestEventSequenceLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'latestEventSequence',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  latestEventSequenceBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'latestEventSequence',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'userMessage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'userMessage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'userMessage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'userMessage',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'userMessage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'userMessage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'userMessage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'userMessage',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'userMessage', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'userMessage', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'userMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'userMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'userMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'userMessageId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'userMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'userMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'userMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'userMessageId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'userMessageId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userMessageIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'userMessageId', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userQuoteIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'userQuote'),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userQuoteIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'userQuote'),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userQuoteEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'userQuote',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userQuoteGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'userQuote',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userQuoteLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'userQuote',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userQuoteBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'userQuote',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userQuoteStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'userQuote',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userQuoteEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'userQuote',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userQuoteContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'userQuote',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userQuoteMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'userQuote',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userQuoteIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'userQuote', value: ''),
      );
    });
  }

  QueryBuilder<
    ConversationAcceptedSeedRecord,
    ConversationAcceptedSeedRecord,
    QAfterFilterCondition
  >
  userQuoteIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'userQuote', value: ''),
      );
    });
  }
}

extension ConversationAcceptedSeedRecordQueryObject
    on
        QueryBuilder<
          ConversationAcceptedSeedRecord,
          ConversationAcceptedSeedRecord,
          QFilterCondition
        > {}
