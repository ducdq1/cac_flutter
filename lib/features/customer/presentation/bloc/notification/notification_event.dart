part of 'notification_bloc.dart';
abstract class BaseNotificationEvent{}

class NotificationEvent extends BaseNotificationEvent {
  final int? value;
   NotificationEvent(this.value);
}


class LoginEvent extends BaseNotificationEvent {
  final String? id;
   LoginEvent(this.id);
}
