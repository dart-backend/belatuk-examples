// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'droid.dart';

// **************************************************************************
// JsonModelGenerator
// **************************************************************************

@generatedSerializable
class Droid extends _Droid {
  Droid({
    this.id,
    this.createdAt,
    this.updatedAt,
    this.name,
    List<Episode> appearsIn = const [],
    List<Character> friends = const [],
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

  /// Doc comments automatically become GraphQL descriptions.
  @override
  List<Character> friends;

  Droid copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
    List<Episode>? appearsIn,
    List<Character>? friends,
  }) {
    return Droid(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      appearsIn: appearsIn ?? this.appearsIn,
      friends: friends ?? this.friends,
    );
  }

  @override
  bool operator ==(other) {
    return other is _Droid &&
        other.id == id &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.name == name &&
        ListEquality<Episode>(DefaultEquality<Episode>())
            .equals(other.appearsIn, appearsIn) &&
        ListEquality<Character>(DefaultEquality<Character>())
            .equals(other.friends, friends);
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
    ]);
  }

  @override
  String toString() {
    return 'Droid(id=$id, createdAt=$createdAt, updatedAt=$updatedAt, name=$name, appearsIn=$appearsIn, friends=$friends)';
  }

  Map<String, dynamic> toJson() {
    return DroidSerializer.toMap(this);
  }
}

// **************************************************************************
// SerializerGenerator
// **************************************************************************

const DroidSerializer droidSerializer = DroidSerializer();

class DroidEncoder extends Converter<Droid, Map> {
  const DroidEncoder();

  @override
  Map convert(Droid model) => DroidSerializer.toMap(model);
}

class DroidDecoder extends Converter<Map, Droid> {
  const DroidDecoder();

  @override
  Droid convert(Map map) => DroidSerializer.fromMap(map);
}

class DroidSerializer extends Codec<Droid, Map> {
  const DroidSerializer();

  /// The name of the JSON Schema of [Droid].
  static const String schemaName = 'Droid';

  /// The JSON Schema of the map that [toMap] writes of [Droid], whose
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
    },
  };

  @override
  DroidEncoder get encoder => const DroidEncoder();

  @override
  DroidDecoder get decoder => const DroidDecoder();

  static Droid fromMap(Map map) {
    return Droid(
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
    );
  }

  /// Adds the JSON Schema of [Droid], and those of the models it
  /// holds, to [schemas], by name.
  static void addJsonSchemas(Map<String, Map<String, dynamic>> schemas) {
    if (schemas.containsKey(schemaName)) return;
    schemas[schemaName] = jsonSchema;
  }

  static Map<String, dynamic> toMap(_Droid? model) {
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
    };
  }
}

abstract class DroidFields {
  static const List<String> allFields = <String>[
    id,
    createdAt,
    updatedAt,
    name,
    appearsIn,
    friends,
  ];

  static const String id = 'id';

  static const String createdAt = 'created_at';

  static const String updatedAt = 'updated_at';

  static const String name = 'name';

  static const String appearsIn = 'appears_in';

  static const String friends = 'friends';
}

// **************************************************************************
// _GraphQLGenerator
// **************************************************************************

/// Auto-generated from [Droid].
final GraphQLObjectType droidGraphQLType = objectType(
  'Droid',
  isInterface: false,
  description: 'Beep! Boop!',
  isTypeOf: instanceOf<_Droid>(),
  interfaces: [characterGraphQLType],
  lazyFields: () => [
    field<dynamic, dynamic>(
      'id',
      graphQLId,
      resolve: (obj, _) => obj is _Droid
          ? obj.id
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "id" of "Droid" from a value of type ${obj.runtimeType}: expected a Map or an instance of Droid.',
            ),
    ),
    field<dynamic, dynamic>(
      'created_at',
      graphQLDate,
      resolve: (obj, _) => obj is _Droid
          ? obj.createdAt
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "created_at" of "Droid" from a value of type ${obj.runtimeType}: expected a Map or an instance of Droid.',
            ),
    ),
    field<dynamic, dynamic>(
      'updated_at',
      graphQLDate,
      resolve: (obj, _) => obj is _Droid
          ? obj.updatedAt
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "updated_at" of "Droid" from a value of type ${obj.runtimeType}: expected a Map or an instance of Droid.',
            ),
    ),
    field<dynamic, dynamic>(
      'name',
      graphQLString,
      resolve: (obj, _) => obj is _Droid
          ? obj.name
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "name" of "Droid" from a value of type ${obj.runtimeType}: expected a Map or an instance of Droid.',
            ),
    ),
    field<dynamic, dynamic>(
      'appears_in',
      listOf(episodeGraphQLType),
      description: 'The list of episodes this droid appears in.',
      resolve: (obj, _) => obj is _Droid
          ? obj.appearsIn
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "appears_in" of "Droid" from a value of type ${obj.runtimeType}: expected a Map or an instance of Droid.',
            ),
    ),
    field<dynamic, dynamic>(
      'friends',
      listOf(characterGraphQLType),
      description: 'Doc comments automatically become GraphQL descriptions.',
      resolve: (obj, _) => obj is _Droid
          ? obj.friends
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "friends" of "Droid" from a value of type ${obj.runtimeType}: expected a Map or an instance of Droid.',
            ),
    ),
  ],
);
