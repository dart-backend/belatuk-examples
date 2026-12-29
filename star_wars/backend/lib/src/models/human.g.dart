// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'human.dart';

// **************************************************************************
// JsonModelGenerator
// **************************************************************************

@generatedSerializable
class Human extends _Human {
  Human({
    this.id,
    this.createdAt,
    this.updatedAt,
    this.name,
    List<Episode> appearsIn = const [],
    List<Character> friends = const [],
    this.totalCredits,
  }) : appearsIn = List.unmodifiable(appearsIn),
       friends = List.unmodifiable(friends);

  @override
  String? id;

  /// The time at which this item was created.
  @override
  DateTime? createdAt;

  /// The last time at which this item was updated.
  @override
  DateTime? updatedAt;

  @override
  String? name;

  @override
  List<Episode> appearsIn;

  @override
  List<Character> friends;

  @override
  int? totalCredits;

  Human copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
    List<Episode>? appearsIn,
    List<Character>? friends,
    int? totalCredits,
  }) {
    return Human(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      appearsIn: appearsIn ?? this.appearsIn,
      friends: friends ?? this.friends,
      totalCredits: totalCredits ?? this.totalCredits,
    );
  }

  @override
  bool operator ==(other) {
    return other is _Human &&
        other.id == id &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.name == name &&
        ListEquality<Episode>(DefaultEquality<Episode>())
            .equals(other.appearsIn, appearsIn) &&
        ListEquality<Character>(DefaultEquality<Character>())
            .equals(other.friends, friends) &&
        other.totalCredits == totalCredits;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      id,
      createdAt,
      updatedAt,
      name,
      appearsIn.length,
      friends.length,
      totalCredits,
    ]);
  }

  @override
  String toString() {
    return 'Human(id=$id, createdAt=$createdAt, updatedAt=$updatedAt, name=$name, appearsIn=$appearsIn, friends=$friends, totalCredits=$totalCredits)';
  }

  Map<String, dynamic> toJson() {
    return HumanSerializer.toMap(this);
  }
}

// **************************************************************************
// SerializerGenerator
// **************************************************************************

const HumanSerializer humanSerializer = HumanSerializer();

class HumanEncoder extends Converter<Human, Map> {
  const HumanEncoder();

  @override
  Map convert(Human model) => HumanSerializer.toMap(model);
}

class HumanDecoder extends Converter<Map, Human> {
  const HumanDecoder();

  @override
  Human convert(Map map) => HumanSerializer.fromMap(map);
}

class HumanSerializer extends Codec<Human, Map> {
  const HumanSerializer();

  /// The name of the JSON Schema of [Human].
  static const String schemaName = 'Human';

  /// The JSON Schema of the map that [toMap] writes of [Human], whose
  /// models are `$ref`s to `#/components/schemas`.
  static const Map<String, dynamic> jsonSchema = {
    'type': 'object',
    'properties': {
      'id': {
        'type': ['string', 'null'],
      },
      'created_at': {
        'type': ['string', 'null'],
        'format': 'date-time',
      },
      'updated_at': {
        'type': ['string', 'null'],
        'format': 'date-time',
      },
      'name': {
        'type': ['string', 'null'],
      },
      'appears_in': {
        'type': 'array',
        'items': {
          'type': 'integer',
          'enum': [0, 1, 2],
          'description': 'The index of Episode: NEWHOPE, EMPIRE, JEDI',
        },
      },
      'friends': {'type': 'array'},
      'total_credits': {
        'type': ['integer', 'null'],
      },
    },
  };

  @override
  HumanEncoder get encoder => const HumanEncoder();

  @override
  HumanDecoder get decoder => const HumanDecoder();

  static Human fromMap(Map map) {
    return Human(
      id: map['id'] as String?,
      createdAt: map['created_at'] != null
          ? (map['created_at'] is DateTime
                ? (map['created_at'] as DateTime)
                : DateTime.parse(map['created_at'].toString()))
          : null,
      updatedAt: map['updated_at'] != null
          ? (map['updated_at'] is DateTime
                ? (map['updated_at'] as DateTime)
                : DateTime.parse(map['updated_at'].toString()))
          : null,
      name: map['name'] as String?,
      appearsIn: map['appears_in'] is Iterable
          ? (map['appears_in'] as Iterable).cast<Episode>().toList()
          : [],
      friends: map['friends'] is Iterable
          ? (map['friends'] as Iterable).cast<Character>().toList()
          : [],
      totalCredits: map['total_credits'] as int?,
    );
  }

  /// Adds the JSON Schema of [Human], and those of the models it
  /// holds, to [schemas], by name.
  static void addJsonSchemas(Map<String, Map<String, dynamic>> schemas) {
    if (schemas.containsKey(schemaName)) return;
    schemas[schemaName] = jsonSchema;
  }

  static Map<String, dynamic> toMap(_Human? model) {
    if (model == null) {
      throw FormatException("Required field [model] cannot be null");
    }
    return {
      'id': model.id,
      'created_at': model.createdAt?.toIso8601String(),
      'updated_at': model.updatedAt?.toIso8601String(),
      'name': model.name,
      'appears_in': model.appearsIn,
      'friends': model.friends,
      'total_credits': model.totalCredits,
    };
  }
}

abstract class HumanFields {
  static const List<String> allFields = <String>[
    id,
    createdAt,
    updatedAt,
    name,
    appearsIn,
    friends,
    totalCredits,
  ];

  static const String id = 'id';

  static const String createdAt = 'created_at';

  static const String updatedAt = 'updated_at';

  static const String name = 'name';

  static const String appearsIn = 'appears_in';

  static const String friends = 'friends';

  static const String totalCredits = 'total_credits';
}

// **************************************************************************
// _GraphQLGenerator
// **************************************************************************

/// Auto-generated from [Human].
final GraphQLObjectType humanGraphQLType = objectType(
  'Human',
  isInterface: false,
  isTypeOf: instanceOf<_Human>(),
  interfaces: [characterGraphQLType],
  lazyFields: () => [
    field<dynamic, dynamic>(
      'id',
      graphQLId,
      resolve: (obj, _) => obj is _Human
          ? obj.id
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "id" of "Human" from a value of type ${obj.runtimeType}: expected a Map or an instance of Human.',
            ),
    ),
    field<dynamic, dynamic>(
      'created_at',
      graphQLDate,
      resolve: (obj, _) => obj is _Human
          ? obj.createdAt
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "created_at" of "Human" from a value of type ${obj.runtimeType}: expected a Map or an instance of Human.',
            ),
    ),
    field<dynamic, dynamic>(
      'updated_at',
      graphQLDate,
      resolve: (obj, _) => obj is _Human
          ? obj.updatedAt
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "updated_at" of "Human" from a value of type ${obj.runtimeType}: expected a Map or an instance of Human.',
            ),
    ),
    field<dynamic, dynamic>(
      'name',
      graphQLString,
      resolve: (obj, _) => obj is _Human
          ? obj.name
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "name" of "Human" from a value of type ${obj.runtimeType}: expected a Map or an instance of Human.',
            ),
    ),
    field<dynamic, dynamic>(
      'appears_in',
      listOf(episodeGraphQLType),
      resolve: (obj, _) => obj is _Human
          ? obj.appearsIn
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "appears_in" of "Human" from a value of type ${obj.runtimeType}: expected a Map or an instance of Human.',
            ),
    ),
    field<dynamic, dynamic>(
      'friends',
      listOf(characterGraphQLType),
      resolve: (obj, _) => obj is _Human
          ? obj.friends
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "friends" of "Human" from a value of type ${obj.runtimeType}: expected a Map or an instance of Human.',
            ),
    ),
    field<dynamic, dynamic>(
      'total_credits',
      graphQLInt,
      resolve: (obj, _) => obj is _Human
          ? obj.totalCredits
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "total_credits" of "Human" from a value of type ${obj.runtimeType}: expected a Map or an instance of Human.',
            ),
    ),
  ],
);
