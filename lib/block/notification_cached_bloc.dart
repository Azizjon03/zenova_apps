import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'notification_cached_event.dart';
import 'notification_cached_state.dart';
import 'package:legal_mobile/modal/notification_modal.dart';

class NotificationCachedBloc extends Bloc<NotificationEvent, NotificationState> {
  final List<NotificationModel> _cachedNotifications = [];

  NotificationCachedBloc() : super(NotificationInitial()) {
    /// Foregroundda kelgan notifikatsiyalarni keshga qo‘shamiz
    on<DoCachingNotificationEvent>((event, emit) {
      _cachedNotifications.insert(0, event.notificationModel);
      emit(NotificationLoaded(List.from(_cachedNotifications)));
    });

    /// Hive dan notificationlarni olib chiqamiz
    on<GetCachedNotificationsEvent>((event, emit) async {
      final box = await Hive.openBox<NotificationModel>("notification");

      final notifications = box.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date)); // Yangi notifikatsiyalar tepada

      emit(NotificationLoaded(notifications));
    });
  }
}
