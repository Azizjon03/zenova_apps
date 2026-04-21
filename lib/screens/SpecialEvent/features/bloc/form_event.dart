abstract class FormEvent {}

class FormButtonProfiles extends FormEvent {
  final int? statusId;
  final int id;
  final String commentary;
  final List<String> images;
  final String eventDate;
  final String submittedAt;
  final double latitude;
  final double longitude;
  final String? phone;
  final String? name;
  final String? user_name;

  FormButtonProfiles({
    this.statusId,
    required this.images,
    required this.commentary,
    required this.latitude,
    required this.longitude,
    required this.eventDate,
    required this.submittedAt,
    required this.id,
    this.phone,
    this.name,
    this.user_name,
  });
}
