import 'package:hive/hive.dart';
import 'package:legal_mobile/modal/notification_modal.dart';



class NotificationModelAdapter extends TypeAdapter<NotificationModel> {
  @override
  final int typeId = 1;

  @override
  NotificationModel read(BinaryReader reader) {
    return NotificationModel(
      title: reader.readString(),
      description: reader.readString(),
      date: reader.read() as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, NotificationModel obj) {
    writer.writeString(obj.title);
    writer.writeString(obj.description);
    writer.write(obj.date);
  }
}