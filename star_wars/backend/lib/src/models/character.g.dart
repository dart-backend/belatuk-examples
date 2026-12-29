// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'character.dart';

// **************************************************************************
// _GraphQLGenerator
// **************************************************************************

/// Auto-generated from [Character].
final GraphQLObjectType characterGraphQLType = objectType(
  'Character',
  isInterface: true,
  interfaces: [],
  lazyFields: () => [
    field<dynamic, dynamic>(
      'id',
      graphQLString,
      resolve: (obj, _) => obj is Character
          ? obj.id
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "id" of "Character" from a value of type ${obj.runtimeType}: expected a Map or an instance of Character.',
            ),
    ),
    field<dynamic, dynamic>(
      'name',
      graphQLString,
      resolve: (obj, _) => obj is Character
          ? obj.name
          : obj == null || obj is Map
          ? null
          : throw GraphQLException.fromMessage(
              'Cannot resolve field "name" of "Character" from a value of type ${obj.runtimeType}: expected a Map or an instance of Character.',
            ),
    ),
  ],
);
