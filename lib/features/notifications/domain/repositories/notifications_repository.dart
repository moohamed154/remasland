import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/features/notifications/domain/entities/app_notification.dart';

/// Pure Dart domain contract for user notifications.
abstract interface class NotificationsRepository {
  Future<Result<({List<AppNotification> items, int unreadCount})>>
  fetchNotifications({bool forceRefresh = false, Object? cancelToken});

  Future<Result<int>> markAsRead(String id);

  Future<Result<int>> markAllAsRead();

  Future<Result<int>> deleteNotification(String id);

  Future<Result<int>> clearAll();
}
