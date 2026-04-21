import 'dart:convert';

class FormlocalModel {
  final int? id;
  // final int? statusId;
  final List<String> images;
  final String commentary;
  final double latitude;
  final double longitude;
  final String eventDate;
  final String submittedAt;
   int isfailed;
  final String? phone;
  final String? name;
  final String? user_name;
  FormlocalModel({
    this.id,
     // this.statusId,
    required this.images,
    required this.commentary,
    required this.latitude,
    required this.longitude,
    required this.eventDate,
    required this.submittedAt,
    required this.isfailed,
     this.phone,
    this.name,
    this.user_name
  });

  factory FormlocalModel.fromJson(Map<String, dynamic> json) {
    return FormlocalModel(
      id: json['id'] as int?,
      // statusId: json['statusId'] as int? ?? 0,
      images: json['images'] != null
          ? List<String>.from(jsonDecode(json['images']))
          : [],
      commentary: json['commentary'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      eventDate: json['eventDate'] as String? ?? '',
      submittedAt: json['submittedAt'] as String? ?? '',
      isfailed: json['isFailed'] as int? ?? 0,
      phone: json['phone'] as String? ?? '',
      name: json['name'] as String? ?? '',
      user_name: json['user_name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      // 'statusId': statusId,
      'images': jsonEncode(images),
      'commentary': commentary,
      'latitude': latitude,
      'longitude': longitude,
      'eventDate': eventDate,
      'submittedAt': submittedAt,
      'isfailed': isfailed,
      'phone': phone,
      'name': name,
      'user_name': user_name,
    };
  }
}
