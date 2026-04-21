// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'result_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ResultModel _$ResultModelFromJson(Map<String, dynamic> json) => _ResultModel(
  data: (json['result'] as List<dynamic>?)
      ?.map((e) => Data.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ResultModelToJson(_ResultModel instance) =>
    <String, dynamic>{'result': instance.data};

_Data _$DataFromJson(Map<String, dynamic> json) => _Data(
  id: (json['id'] as num?)?.toInt(),
  name: json['name'] as String?,
  description: json['description'] as String?,
  origin: json['origin'] as String?,
  deleted_at: json['deleted_at'],
  created_at: json['created_at'] as String?,
  updated_at: json['updated_at'] as String?,
  translations: (json['translations'] as List<dynamic>?)
      ?.map((e) => Translations.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$DataToJson(_Data instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'origin': instance.origin,
  'deleted_at': instance.deleted_at,
  'created_at': instance.created_at,
  'updated_at': instance.updated_at,
  'translations': instance.translations,
};

_Translations _$TranslationsFromJson(Map<String, dynamic> json) =>
    _Translations(
      id: (json['id'] as num?)?.toInt(),
      task_type_id: (json['task_type_id'] as num?)?.toInt(),
      locale: json['locale'] as String?,
      description: json['description'] as String?,
      created_at: json['created_at'] as String?,
      updated_at: json['updated_at'] as String?,
    );

Map<String, dynamic> _$TranslationsToJson(_Translations instance) =>
    <String, dynamic>{
      'id': instance.id,
      'task_type_id': instance.task_type_id,
      'locale': instance.locale,
      'description': instance.description,
      'created_at': instance.created_at,
      'updated_at': instance.updated_at,
    };
