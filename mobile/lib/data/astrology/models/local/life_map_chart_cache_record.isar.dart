// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'life_map_chart_cache_record.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetLifeMapChartCacheRecordCollection on Isar {
  IsarCollection<LifeMapChartCacheRecord> get lifeMapChartCacheRecords =>
      this.collection();
}

const LifeMapChartCacheRecordSchema = CollectionSchema(
  name: r'LifeMapChartCacheRecord',
  id: 2088774418291347765,
  properties: {
    r'cacheKey': PropertySchema(
      id: 0,
      name: r'cacheKey',
      type: IsarType.string,
    ),
    r'encryptedPayload': PropertySchema(
      id: 1,
      name: r'encryptedPayload',
      type: IsarType.string,
    ),
    r'ownerUserId': PropertySchema(
      id: 2,
      name: r'ownerUserId',
      type: IsarType.string,
    ),
  },

  estimateSize: _lifeMapChartCacheRecordEstimateSize,
  serialize: _lifeMapChartCacheRecordSerialize,
  deserialize: _lifeMapChartCacheRecordDeserialize,
  deserializeProp: _lifeMapChartCacheRecordDeserializeProp,
  idName: r'id',
  indexes: {
    r'ownerUserId_cacheKey': IndexSchema(
      id: 3435364655759439409,
      name: r'ownerUserId_cacheKey',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'ownerUserId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
        IndexPropertySchema(
          name: r'cacheKey',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _lifeMapChartCacheRecordGetId,
  getLinks: _lifeMapChartCacheRecordGetLinks,
  attach: _lifeMapChartCacheRecordAttach,
  version: '3.3.2',
);

int _lifeMapChartCacheRecordEstimateSize(
  LifeMapChartCacheRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.cacheKey.length * 3;
  bytesCount += 3 + object.encryptedPayload.length * 3;
  bytesCount += 3 + object.ownerUserId.length * 3;
  return bytesCount;
}

void _lifeMapChartCacheRecordSerialize(
  LifeMapChartCacheRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.cacheKey);
  writer.writeString(offsets[1], object.encryptedPayload);
  writer.writeString(offsets[2], object.ownerUserId);
}

LifeMapChartCacheRecord _lifeMapChartCacheRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = LifeMapChartCacheRecord();
  object.cacheKey = reader.readString(offsets[0]);
  object.encryptedPayload = reader.readString(offsets[1]);
  object.id = id;
  object.ownerUserId = reader.readString(offsets[2]);
  return object;
}

P _lifeMapChartCacheRecordDeserializeProp<P>(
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
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _lifeMapChartCacheRecordGetId(LifeMapChartCacheRecord object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _lifeMapChartCacheRecordGetLinks(
  LifeMapChartCacheRecord object,
) {
  return [];
}

void _lifeMapChartCacheRecordAttach(
  IsarCollection<dynamic> col,
  Id id,
  LifeMapChartCacheRecord object,
) {
  object.id = id;
}

extension LifeMapChartCacheRecordByIndex
    on IsarCollection<LifeMapChartCacheRecord> {
  Future<LifeMapChartCacheRecord?> getByOwnerUserIdCacheKey(
    String ownerUserId,
    String cacheKey,
  ) {
    return getByIndex(r'ownerUserId_cacheKey', [ownerUserId, cacheKey]);
  }

  LifeMapChartCacheRecord? getByOwnerUserIdCacheKeySync(
    String ownerUserId,
    String cacheKey,
  ) {
    return getByIndexSync(r'ownerUserId_cacheKey', [ownerUserId, cacheKey]);
  }

  Future<bool> deleteByOwnerUserIdCacheKey(
    String ownerUserId,
    String cacheKey,
  ) {
    return deleteByIndex(r'ownerUserId_cacheKey', [ownerUserId, cacheKey]);
  }

  bool deleteByOwnerUserIdCacheKeySync(String ownerUserId, String cacheKey) {
    return deleteByIndexSync(r'ownerUserId_cacheKey', [ownerUserId, cacheKey]);
  }

  Future<List<LifeMapChartCacheRecord?>> getAllByOwnerUserIdCacheKey(
    List<String> ownerUserIdValues,
    List<String> cacheKeyValues,
  ) {
    final len = ownerUserIdValues.length;
    assert(
      cacheKeyValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([ownerUserIdValues[i], cacheKeyValues[i]]);
    }

    return getAllByIndex(r'ownerUserId_cacheKey', values);
  }

  List<LifeMapChartCacheRecord?> getAllByOwnerUserIdCacheKeySync(
    List<String> ownerUserIdValues,
    List<String> cacheKeyValues,
  ) {
    final len = ownerUserIdValues.length;
    assert(
      cacheKeyValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([ownerUserIdValues[i], cacheKeyValues[i]]);
    }

    return getAllByIndexSync(r'ownerUserId_cacheKey', values);
  }

  Future<int> deleteAllByOwnerUserIdCacheKey(
    List<String> ownerUserIdValues,
    List<String> cacheKeyValues,
  ) {
    final len = ownerUserIdValues.length;
    assert(
      cacheKeyValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([ownerUserIdValues[i], cacheKeyValues[i]]);
    }

    return deleteAllByIndex(r'ownerUserId_cacheKey', values);
  }

  int deleteAllByOwnerUserIdCacheKeySync(
    List<String> ownerUserIdValues,
    List<String> cacheKeyValues,
  ) {
    final len = ownerUserIdValues.length;
    assert(
      cacheKeyValues.length == len,
      'All index values must have the same length',
    );
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([ownerUserIdValues[i], cacheKeyValues[i]]);
    }

    return deleteAllByIndexSync(r'ownerUserId_cacheKey', values);
  }

  Future<Id> putByOwnerUserIdCacheKey(LifeMapChartCacheRecord object) {
    return putByIndex(r'ownerUserId_cacheKey', object);
  }

  Id putByOwnerUserIdCacheKeySync(
    LifeMapChartCacheRecord object, {
    bool saveLinks = true,
  }) {
    return putByIndexSync(
      r'ownerUserId_cacheKey',
      object,
      saveLinks: saveLinks,
    );
  }

  Future<List<Id>> putAllByOwnerUserIdCacheKey(
    List<LifeMapChartCacheRecord> objects,
  ) {
    return putAllByIndex(r'ownerUserId_cacheKey', objects);
  }

  List<Id> putAllByOwnerUserIdCacheKeySync(
    List<LifeMapChartCacheRecord> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(
      r'ownerUserId_cacheKey',
      objects,
      saveLinks: saveLinks,
    );
  }
}

extension LifeMapChartCacheRecordQueryWhereSort
    on QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QWhere> {
  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterWhere>
  anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension LifeMapChartCacheRecordQueryWhere
    on
        QueryBuilder<
          LifeMapChartCacheRecord,
          LifeMapChartCacheRecord,
          QWhereClause
        > {
  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterWhereClause
  >
  idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterWhereClause
  >
  ownerUserIdEqualToAnyCacheKey(String ownerUserId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'ownerUserId_cacheKey',
          value: [ownerUserId],
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterWhereClause
  >
  ownerUserIdNotEqualToAnyCacheKey(String ownerUserId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_cacheKey',
                lower: [],
                upper: [ownerUserId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_cacheKey',
                lower: [ownerUserId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_cacheKey',
                lower: [ownerUserId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_cacheKey',
                lower: [],
                upper: [ownerUserId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterWhereClause
  >
  ownerUserIdCacheKeyEqualTo(String ownerUserId, String cacheKey) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'ownerUserId_cacheKey',
          value: [ownerUserId, cacheKey],
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterWhereClause
  >
  ownerUserIdEqualToCacheKeyNotEqualTo(String ownerUserId, String cacheKey) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_cacheKey',
                lower: [ownerUserId],
                upper: [ownerUserId, cacheKey],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_cacheKey',
                lower: [ownerUserId, cacheKey],
                includeLower: false,
                upper: [ownerUserId],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_cacheKey',
                lower: [ownerUserId, cacheKey],
                includeLower: false,
                upper: [ownerUserId],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ownerUserId_cacheKey',
                lower: [ownerUserId],
                upper: [ownerUserId, cacheKey],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension LifeMapChartCacheRecordQueryFilter
    on
        QueryBuilder<
          LifeMapChartCacheRecord,
          LifeMapChartCacheRecord,
          QFilterCondition
        > {
  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  cacheKeyEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'cacheKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  cacheKeyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'cacheKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  cacheKeyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'cacheKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  cacheKeyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'cacheKey',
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  cacheKeyStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'cacheKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  cacheKeyEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'cacheKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  cacheKeyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'cacheKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  cacheKeyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'cacheKey',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  cacheKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'cacheKey', value: ''),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  cacheKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'cacheKey', value: ''),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  encryptedPayloadEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'encryptedPayload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  encryptedPayloadGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'encryptedPayload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  encryptedPayloadLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'encryptedPayload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  encryptedPayloadBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'encryptedPayload',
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  encryptedPayloadStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'encryptedPayload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  encryptedPayloadEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'encryptedPayload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  encryptedPayloadContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'encryptedPayload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  encryptedPayloadMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'encryptedPayload',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  encryptedPayloadIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'encryptedPayload', value: ''),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  encryptedPayloadIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'encryptedPayload', value: ''),
      );
    });
  }

  QueryBuilder<
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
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
    LifeMapChartCacheRecord,
    LifeMapChartCacheRecord,
    QAfterFilterCondition
  >
  ownerUserIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'ownerUserId', value: ''),
      );
    });
  }
}

extension LifeMapChartCacheRecordQueryObject
    on
        QueryBuilder<
          LifeMapChartCacheRecord,
          LifeMapChartCacheRecord,
          QFilterCondition
        > {}

extension LifeMapChartCacheRecordQueryLinks
    on
        QueryBuilder<
          LifeMapChartCacheRecord,
          LifeMapChartCacheRecord,
          QFilterCondition
        > {}

extension LifeMapChartCacheRecordQuerySortBy
    on QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QSortBy> {
  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterSortBy>
  sortByCacheKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cacheKey', Sort.asc);
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterSortBy>
  sortByCacheKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cacheKey', Sort.desc);
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterSortBy>
  sortByEncryptedPayload() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encryptedPayload', Sort.asc);
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterSortBy>
  sortByEncryptedPayloadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encryptedPayload', Sort.desc);
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterSortBy>
  sortByOwnerUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUserId', Sort.asc);
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterSortBy>
  sortByOwnerUserIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUserId', Sort.desc);
    });
  }
}

extension LifeMapChartCacheRecordQuerySortThenBy
    on
        QueryBuilder<
          LifeMapChartCacheRecord,
          LifeMapChartCacheRecord,
          QSortThenBy
        > {
  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterSortBy>
  thenByCacheKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cacheKey', Sort.asc);
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterSortBy>
  thenByCacheKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cacheKey', Sort.desc);
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterSortBy>
  thenByEncryptedPayload() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encryptedPayload', Sort.asc);
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterSortBy>
  thenByEncryptedPayloadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encryptedPayload', Sort.desc);
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterSortBy>
  thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterSortBy>
  thenByOwnerUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUserId', Sort.asc);
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QAfterSortBy>
  thenByOwnerUserIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUserId', Sort.desc);
    });
  }
}

extension LifeMapChartCacheRecordQueryWhereDistinct
    on
        QueryBuilder<
          LifeMapChartCacheRecord,
          LifeMapChartCacheRecord,
          QDistinct
        > {
  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QDistinct>
  distinctByCacheKey({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cacheKey', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QDistinct>
  distinctByEncryptedPayload({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'encryptedPayload',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, LifeMapChartCacheRecord, QDistinct>
  distinctByOwnerUserId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ownerUserId', caseSensitive: caseSensitive);
    });
  }
}

extension LifeMapChartCacheRecordQueryProperty
    on
        QueryBuilder<
          LifeMapChartCacheRecord,
          LifeMapChartCacheRecord,
          QQueryProperty
        > {
  QueryBuilder<LifeMapChartCacheRecord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, String, QQueryOperations>
  cacheKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cacheKey');
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, String, QQueryOperations>
  encryptedPayloadProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'encryptedPayload');
    });
  }

  QueryBuilder<LifeMapChartCacheRecord, String, QQueryOperations>
  ownerUserIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ownerUserId');
    });
  }
}
