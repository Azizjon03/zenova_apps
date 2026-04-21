import 'package:equatable/equatable.dart';
import 'package:legal_mobile/modal/notification_modal.dart';

abstract class NotificationEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class DoCachingNotificationEvent extends NotificationEvent {
  final NotificationModel notificationModel;

  DoCachingNotificationEvent({required this.notificationModel});

  @override
  List<Object?> get props => [notificationModel];
}

class GetCachedNotificationsEvent extends NotificationEvent {}
