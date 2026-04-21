class NotificationModel {
  final String title;
  final String description;
  final DateTime date;

  NotificationModel({
    required this.title,
    required this.description,
    required this.date,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      title: json['title'],
      description: json['description'],
      date: DateTime.parse(json['date']),
    );
  }
}
