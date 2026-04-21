// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pdf_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PdfModel _$PdfModelFromJson(Map<String, dynamic> json) => _PdfModel(
  id: (json['id'] as num?)?.toInt(),
  end_date: json['end_date'] as String?,
  is_activ: (json['is_activ'] as num?)?.toInt(),
  uid: json['uid'] as String?,
  company: json['company'] == null
      ? null
      : Company.fromJson(json['company'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PdfModelToJson(_PdfModel instance) => <String, dynamic>{
  'id': instance.id,
  'end_date': instance.end_date,
  'is_activ': instance.is_activ,
  'uid': instance.uid,
  'company': instance.company,
};

_Company _$CompanyFromJson(Map<String, dynamic> json) => _Company(
  id: (json['id'] as num?)?.toInt(),
  end_date: json['name'] as String?,
);

Map<String, dynamic> _$CompanyToJson(_Company instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.end_date,
};
