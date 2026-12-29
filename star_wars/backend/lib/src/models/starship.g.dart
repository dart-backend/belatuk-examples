// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'starship.dart';

// **************************************************************************
// JsonModelGenerator
// **************************************************************************

@generatedSerializable
class Starship extends _Starship {
  Starship({this.id, this.createdAt, this.updatedAt, this.name, this.length});

  /// A unique identifier corresponding to this item.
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
  int? length;

  Starship copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
    int? length,
  }) {
    return Starship(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      length: length ?? this.length,
    );
  }

  @override
  bool operator ==(other) {
    return other is _Starship &&
        other.id == id &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.name == name &&
        other.length == length;
  }

  @override
  int get hashCode {
    return Object.hashAll([id, createdAt, updatedAt, name, length]);
  }

  @override
  String toString() {
    return 'Starship(id=$id, createdAt=$createdAt, updatedAt=$updatedAt, name=$name, length=$length)';
  }

  Map<String, dynamic> toJson() {
    return StarshipSerializer.toMap(this);
  }
}

// **************************************************************************
// SerializerGenerator
// **************************************************************************

const StarshipSerializer starshipSerializer = StarshipSerializer();

class StarshipEncoder extends Converter<Starship, Map> {
  const StarshipEncoder();

  @override
  Map convert(Starship model) => StarshipSerializer.toMap(model);
}

class StarshipDecoder extends Converter<Map, Starship> {
  const StarshipDecoder();

  @override
  Starship convert(Map map) => StarshipSerializer.fromMap(map);
}

class StarshipSerializer extends Codec<Starship, Map> {
  const StarshipSerializer();

  /// The name of the JSON Schema of [Starship].
  static const String schemaName = 'Starship';

  /// The JSON Schema of the map that [toMap] writes of [Starship], whose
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
      'length': {
        'type': ['integer', 'null'],
      },
    },
  };

  @override
  StarshipEncoder get encoder => const StarshipEncoder();

  @override
  StarshipDecoder get decoder => const StarshipDecoder();

  static Starship fromMap(Map map) {
    return Starship(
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
      length: map['length'] as int?,
    );
  }

  /// Adds the JSON Schema of [Starship], and those of the models it
  /// holds, to [schemas], by name.
  static void addJsonSchemas(Map<String, Map<String, dynamic>> schemas) {
    if (schemas.containsKey(schemaName)) return;
    schemas[schemaName] = jsonSchema;
  }

  static Map<String, dynamic> toMap(_Starship? model) {
    if (model == null) {
      throw FormatException("Required field [model] cannot be null");
    }
    return {
      'id': model.id,
      'created_at': model.createdAt?.toIso8601String(),
      'updated_at': model.updatedAt?.toIso8601String(),
      'name': model.name,
      'length': model.length,
    };
  }
}

abstract class StarshipFields {
  static const List<String> allFields = <String>[
    id,
    createdAt,
    updatedAt,
    name,
    length,
  ];

  static const String id = 'id';

  static const String createdAt = 'created_at';

  static const String updatedAt = 'updated_at';

  static const String name = 'name';

  static const String length = 'length';
}

// **************************************************************************
// _GraphQLGenerator
// **************************************************************************

/// Auto-generated from [Starship].
final GraphQLObjectType starshipGraphQLType = objectType(
  'Starship',
  isInterface: false,
  isTypeOf: instanceOf<_Starship>(),
  interfaces: [],
  lazyFields: () => [
    field<dynamic, dynamic>(
      'id',
      graphQLId,
      resolve: (obj, _) => obj is _Starship
          ? obj.id
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "id" of "Starship" from a value of type ${obj.runtimeType}: expected a Map or an instance of Starship.',
            ),
    ),
    field<dynamic, dynamic>(
      'created_at',
      graphQLDate,
      resolve: (obj, _) => obj is _Starship
          ? obj.createdAt
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "created_at" of "Starship" from a value of type ${obj.runtimeType}: expected a Map or an instance of Starship.',
            ),
    ),
    field<dynamic, dynamic>(
      'updated_at',
      graphQLDate,
      resolve: (obj, _) => obj is _Starship
          ? obj.updatedAt
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "updated_at" of "Starship" from a value of type ${obj.runtimeType}: expected a Map or an instance of Starship.',
            ),
    ),
    field<dynamic, dynamic>(
      'name',
      graphQLString,
      resolve: (obj, _) => obj is _Starship
          ? obj.name
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "name" of "Starship" from a value of type ${obj.runtimeType}: expected a Map or an instance of Starship.',
            ),
    ),
    field<dynamic, dynamic>(
      'length',
      graphQLInt,
      resolve: (obj, _) => obj is _Starship
          ? obj.length
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "length" of "Starship" from a value of type ${obj.runtimeType}: expected a Map or an instance of Starship.',
            ),
    ),
  ],
);
