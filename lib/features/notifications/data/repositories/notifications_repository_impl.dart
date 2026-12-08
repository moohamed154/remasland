import 'package:dio/dio.dart';
import 'package:remas_land/core/cache/cache_policy.dart';
import 'package:remas_land/core/constants/api_endpoints.dart';
import 'package:remas_land/core/network/api_client.dart';
import 'package:remas_land/core/network/api_result.dart';
import 'package:remas_land/core/network/safe_api_call.dart';
import 'package:remas_land/features/notifications/domain/entities/app_notification.dart';
import 'package:remas_land/features/notifications/domain/repositories/notifications_repository.dart';

/// Concrete [NotificationsRepository] wired to `/api/v1/notifications`.
class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<Result<({List<AppNotification> items, int unreadCount})>>
  fetchNotifications({bool forceRefresh = false, Object? cancelToken}) {
    return safeApiCall<({List<AppNotification> items, int unreadCount})>(
      () async {
        final response = await _apiClient.get<Map<String, dynamic>>(
          ApiEndpoints.notifications,
          options: forceRefresh ? ApiCacheConfig.forceRefreshOptions() : null,
          cancelToken: cancelToken is CancelToken ? cancelToken : null,
        );
        final rawList =
            (response.data?['data'] as List<dynamic>?) ?? <dynamic>[];
        final items = rawList
            .whereType<Map<String, dynamic>>()
            .map(_fromJson)
            .toList(growable: false);
        final meta = response.data?['meta'] as Map<String, dynamic>?;
        final unreadCount =
            (meta?['unread_count'] as num?)?.toInt() ??
            items.where((n) => !n.isRead).length;
        return (items: items, unreadCount: unreadCount);
      },
    );
  }

  @override
  Future<Result<int>> markAsRead(String id) {
    return safeApiCall<int>(() async {
      final response = await _apiClient.patch<Map<String, dynamic>>(
        ApiEndpoints.notificationMarkRead(id),
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      return (data?['unread_count'] as num?)?.toInt() ?? 0;
    });
  }

  @override
  Future<Result<int>> markAllAsRead() {
    return safeApiCall<int>(() async {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.notificationsReadAll,
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      return (data?['unread_count'] as num?)?.toInt() ?? 0;
    });
  }

  @override
  Future<Result<int>> deleteNotification(String id) {
    return safeApiCall<int>(() async {
      final response = await _apiClient.delete<Map<String, dynamic>>(
        ApiEndpoints.notificationById(id),
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      return (data?['unread_count'] as num?)?.toInt() ?? 0;
    });
  }

  @override
  Future<Result<int>> clearAll() {
    return safeApiCall<int>(() async {
      await _apiClient.delete<Map<String, dynamic>>(ApiEndpoints.notifications);
      return 0;
    });
  }

  AppNotification _fromJson(Map<String, dynamic> json) {
    final typeStr = (json['type'] ?? 'offer').toString();
    final type = NotificationType.values.firstWhere(
      (e) => e.name == typeStr,
      orElse: () => NotificationType.offer,
    );
    final rawDate = (json['created_at'] ?? '').toString();
    final parsedDate = DateTime.tryParse(rawDate)?.toLocal() ?? DateTime.now();

    return AppNotification(
      id: (json['id'] ?? '').toString(),
      type: type,
      titleEn: (json['title_en'] ?? '').toString(),
      titleAr: (json['title_ar'] ?? '').toString(),
      bodyEn: (json['body_en'] ?? '').toString(),
      bodyAr: (json['body_ar'] ?? '').toString(),
      actionRoute: json['action_route'] as String?,
      isRead: (json['is_read'] as bool?) ?? false,
      createdAt: parsedDate,
    );
  }
}
