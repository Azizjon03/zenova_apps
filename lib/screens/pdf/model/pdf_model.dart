import 'package:freezed_annotation/freezed_annotation.dart';

part 'pdf_model.freezed.dart';
part 'pdf_model.g.dart';

@freezed
class PdfModel with _$PdfModel {
  const factory PdfModel({
    @JsonKey(name: 'id') int? id,
    @JsonKey(name: 'end_date') String? end_date,
    @JsonKey(name: 'is_activ') int? is_activ,
    @JsonKey(name: 'uid') String? uid,
    @JsonKey(name: 'company') Company? company,
  }) = _PdfModel;

  factory PdfModel.fromJson(Map<String, dynamic> json) =>
      _$PdfModelFromJson(json);

  @override
  // TODO: implement company
  Company? get company => throw UnimplementedError();

  @override
  // TODO: implement end_date
  String? get end_date => throw UnimplementedError();

  @override
  // TODO: implement id
  int? get id => throw UnimplementedError();

  @override
  // TODO: implement is_activ
  int? get is_activ => throw UnimplementedError();

  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }

  @override
  // TODO: implement uid
  String? get uid => throw UnimplementedError();
}

@freezed
class Company with _$Company {
  const factory Company({
    @JsonKey(name: 'id') int? id,
    @JsonKey(name: 'name') String? end_date,
  }) = _Company;

  factory Company.fromJson(Map<String, dynamic> json) =>
      _$CompanyFromJson(json);

  @override
  // TODO: implement end_date
  String? get end_date => throw UnimplementedError();

  @override
  // TODO: implement id
  int? get id => throw UnimplementedError();

  @override
  Map<String, dynamic> toJson() {
    // TODO: implement toJson
    throw UnimplementedError();
  }
}
