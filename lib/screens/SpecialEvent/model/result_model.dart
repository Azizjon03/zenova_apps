import 'package:freezed_annotation/freezed_annotation.dart';

part 'result_model.freezed.dart';
part 'result_model.g.dart';

@freezed
class ResultModel with _$ResultModel {
  const factory ResultModel({@JsonKey(name: 'result') List<Data>? data}) =
      _ResultModel;

  factory ResultModel.fromJson(Map<String, dynamic> json) =>
      _$ResultModelFromJson(json);

  @override
  // TODO: implement data
  List<Data>? get data => throw UnimplementedError();

  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }
}

@freezed
class Data with _$Data {
  const factory Data({
    int? id,
    @JsonKey(name: 'name') String? name,
    @JsonKey(name: 'description') String? description,
    @JsonKey(name: 'origin') String? origin,
    @JsonKey(name: 'deleted_at') dynamic deleted_at,
    @JsonKey(name: 'created_at') String? created_at,
    @JsonKey(name: 'updated_at') String? updated_at,
    @JsonKey(name: 'translations') List<Translations>? translations,
  }) = _Data;

  factory Data.fromJson(Map<String, dynamic> json) => _$DataFromJson(json);

  @override
  // TODO: implement created_at
  String? get created_at => throw UnimplementedError();

  @override
  // TODO: implement deleted_at
  get deleted_at => throw UnimplementedError();

  @override
  // TODO: implement description
  String? get description => throw UnimplementedError();

  @override
  // TODO: implement id
  int? get id => throw UnimplementedError();

  @override
  // TODO: implement name
  String? get name => throw UnimplementedError();

  @override
  // TODO: implement origin
  String? get origin => throw UnimplementedError();

  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }

  @override
  // TODO: implement translations
  List<Translations>? get translations => throw UnimplementedError();

  @override
  // TODO: implement updated_at
  String? get updated_at => throw UnimplementedError();
}

@freezed
class Translations with _$Translations {
  const factory Translations({
    int? id,
    @JsonKey(name: 'task_type_id') int? task_type_id,
    @JsonKey(name: 'locale') String? locale,
    @JsonKey(name: 'description') String? description,
    @JsonKey(name: 'created_at') String? created_at,
    @JsonKey(name: 'updated_at') String? updated_at,
  }) = _Translations;

  factory Translations.fromJson(Map<String, dynamic> json) =>
      _$TranslationsFromJson(json);

  @override
  // TODO: implement created_at
  String? get created_at => throw UnimplementedError();

  @override
  // TODO: implement description
  String? get description => throw UnimplementedError();

  @override
  // TODO: implement id
  int? get id => throw UnimplementedError();

  @override
  // TODO: implement locale
  String? get locale => throw UnimplementedError();

  @override
  // TODO: implement task_type_id
  int? get task_type_id => throw UnimplementedError();

  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }

  @override
  // TODO: implement updated_at
  String? get updated_at => throw UnimplementedError();
}
