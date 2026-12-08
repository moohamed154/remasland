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
    this.isSelectionMode = false,
    this.selectedIds = const <String>{},
    this.failure,
  });

  final NotificationsStatus status;
  final List<AppNotification> items;
  final NotificationsFilter filter;
  final int unreadCount;
  final bool isSelectionMode;
  final Set<String> selectedIds;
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
    bool? isSelectionMode,
    Set<String>? selectedIds,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      filter: filter ?? this.filter,
      unreadCount: unreadCount ?? this.unreadCount,
      isSelectionMode: isSelectionMode ?? this.isSelectionMode,
      selectedIds: selectedIds ?? this.selectedIds,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    items,
    filter,
    unreadCount,
    isSelectionMode,
    selectedIds,
    failure,
  ];
}
