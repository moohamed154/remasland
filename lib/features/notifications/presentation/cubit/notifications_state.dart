import 'package:equatable/equatable.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/features/notifications/domain/entities/app_notification.dart';

enum NotificationsStatus { initial, loading, success, failure }

enum NotificationsFilter { all, unread }

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.items = const <AppNotification>[],
    this.filter = NotificationsFilter.all,
    this.unreadCount = 0,
    this.failure,
  });

  final NotificationsStatus status;
  final List<AppNotification> items;
  final NotificationsFilter filter;
  final int unreadCount;
  final AppFailure? failure;

  List<AppNotification> get visibleItems {
    if (filter == NotificationsFilter.unread) {
      return items.where((n) => !n.isRead).toList(growable: false);
    }
    return items;
  }

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<AppNotification>? items,
    NotificationsFilter? filter,
    int? unreadCount,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      filter: filter ?? this.filter,
      unreadCount: unreadCount ?? this.unreadCount,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    items,
    filter,
    unreadCount,
    failure,
  ];
}
