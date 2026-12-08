import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/core/session/notification_badge_cubit.dart';
import 'package:remas_land/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:remas_land/features/notifications/presentation/cubit/notifications_state.dart';

/// Manages Notifications feed, read/unread filters, optimistic read & delete
/// mutations, and keeps [NotificationBadgeCubit] synchronized across the app.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({required this._repository, this._badgeCubit})
    : super(const NotificationsState());

  final NotificationsRepository _repository;
  final NotificationBadgeCubit? _badgeCubit;
  CancelToken? _cancelToken;

  Future<void> loadNotifications({bool forceRefresh = false}) async {
    _cancelToken?.cancel('Reloading notifications');
    final token = CancelToken();
    _cancelToken = token;

    if (state.items.isEmpty || forceRefresh) {
      emit(
        state.copyWith(status: NotificationsStatus.loading, clearFailure: true),
      );
    }

    final result = await _repository.fetchNotifications(
      forceRefresh: forceRefresh,
      cancelToken: token,
    );
    if (isClosed) return;

    result.when(
      success: (payload) {
        _badgeCubit?.setCount(payload.unreadCount);
        emit(
          state.copyWith(
            status: NotificationsStatus.success,
            items: payload.items,
            unreadCount: payload.unreadCount,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(status: NotificationsStatus.failure, failure: failure),
        );
      },
    );
  }

  void setFilter(NotificationsFilter filter) {
    if (filter == state.filter) return;
    emit(
      state.copyWith(
        filter: filter,
        isSelectionMode: false,
        selectedIds: const <String>{},
      ),
    );
  }

  void toggleSelectionMode() {
    if (state.isSelectionMode) {
      emit(
        state.copyWith(isSelectionMode: false, selectedIds: const <String>{}),
      );
    } else if (state.visibleItems.isNotEmpty) {
      emit(state.copyWith(isSelectionMode: true));
    }
  }

  void toggleSelect(String id) {
    final next = Set<String>.from(state.selectedIds);
    if (!next.add(id)) {
      next.remove(id);
    }
    emit(
      state.copyWith(
        isSelectionMode: next.isNotEmpty || state.isSelectionMode,
        selectedIds: next,
      ),
    );
  }

  void toggleSelectAllVisible() {
    final visibleIds = state.visibleItems.map((n) => n.id).toSet();
    if (visibleIds.isEmpty) return;
    final allSelected =
        visibleIds.isNotEmpty &&
        visibleIds.every((id) => state.selectedIds.contains(id));
    emit(
      state.copyWith(
        isSelectionMode: true,
        selectedIds: allSelected ? const <String>{} : visibleIds,
      ),
    );
  }

  void exitSelectionMode() {
    if (!state.isSelectionMode && state.selectedIds.isEmpty) return;
    emit(state.copyWith(isSelectionMode: false, selectedIds: const <String>{}));
  }

  Future<void> markSelectedAsRead() async {
    final ids = state.selectedIds
        .where((id) => state.items.any((n) => n.id == id && !n.isRead))
        .toList(growable: false);
    if (ids.isEmpty) {
      exitSelectionMode();
      return;
    }

    final previousItems = state.items;
    final previousUnread = state.unreadCount;
    final idSet = ids.toSet();
    final optimisticItems = state.items
        .map((n) => idSet.contains(n.id) ? n.copyWith(isRead: true) : n)
        .toList(growable: false);
    final optimisticUnread = optimisticItems.where((n) => !n.isRead).length;

    _badgeCubit?.setCount(optimisticUnread);
    emit(
      state.copyWith(
        items: optimisticItems,
        unreadCount: optimisticUnread,
        isSelectionMode: false,
        selectedIds: const <String>{},
        clearFailure: true,
      ),
    );

    final results = await Future.wait(ids.map(_repository.markAsRead));
    if (isClosed) return;

    var failed = false;
    int? latestServerUnread;
    for (final res in results) {
      res.when(
        success: (u) => latestServerUnread = u,
        failure: (f) {
          failed = true;
          emit(
            state.copyWith(
              items: previousItems,
              unreadCount: previousUnread,
              failure: f,
            ),
          );
          _badgeCubit?.setCount(previousUnread);
        },
      );
      if (failed) return;
    }

    if (latestServerUnread != null) {
      _badgeCubit?.setCount(latestServerUnread!);
      emit(state.copyWith(unreadCount: latestServerUnread));
    }
  }

  Future<void> deleteSelected() async {
    final ids = state.selectedIds.toList(growable: false);
    if (ids.isEmpty) {
      exitSelectionMode();
      return;
    }

    final previousItems = state.items;
    final previousUnread = state.unreadCount;
    final idSet = ids.toSet();
    final optimisticItems = state.items
        .where((n) => !idSet.contains(n.id))
        .toList(growable: false);
    final optimisticUnread = optimisticItems.where((n) => !n.isRead).length;

    _badgeCubit?.setCount(optimisticUnread);
    emit(
      state.copyWith(
        items: optimisticItems,
        unreadCount: optimisticUnread,
        isSelectionMode: false,
        selectedIds: const <String>{},
        clearFailure: true,
      ),
    );

    final results = await Future.wait(ids.map(_repository.deleteNotification));
    if (isClosed) return;

    var failed = false;
    int? latestServerUnread;
    for (final res in results) {
      res.when(
        success: (u) => latestServerUnread = u,
        failure: (f) {
          failed = true;
          emit(
            state.copyWith(
              items: previousItems,
              unreadCount: previousUnread,
              failure: f,
            ),
          );
          _badgeCubit?.setCount(previousUnread);
        },
      );
      if (failed) return;
    }

    if (latestServerUnread != null) {
      _badgeCubit?.setCount(latestServerUnread!);
      emit(state.copyWith(unreadCount: latestServerUnread));
    }
  }

  Future<void> markAsRead(String id) async {
    final target = state.items.where((n) => n.id == id).firstOrNull;
    if (target == null || target.isRead) return;

    final previousItems = state.items;
    final previousUnread = state.unreadCount;
    final optimisticItems = state.items
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList(growable: false);
    final optimisticUnread = (previousUnread - 1).clamp(0, 999);

    _badgeCubit?.setCount(optimisticUnread);
    emit(
      state.copyWith(
        items: optimisticItems,
        unreadCount: optimisticUnread,
        clearFailure: true,
      ),
    );

    final result = await _repository.markAsRead(id);
    if (isClosed) return;

    result.when(
      success: (serverUnread) {
        _badgeCubit?.setCount(serverUnread);
        emit(state.copyWith(unreadCount: serverUnread));
      },
      failure: (failure) {
        _badgeCubit?.setCount(previousUnread);
        emit(
          state.copyWith(
            items: previousItems,
            unreadCount: previousUnread,
            failure: failure,
          ),
        );
      },
    );
  }

  Future<void> markAllAsRead() async {
    if (state.unreadCount == 0) return;

    final previousItems = state.items;
    final previousUnread = state.unreadCount;
    final optimisticItems = state.items
        .map((n) => n.copyWith(isRead: true))
        .toList(growable: false);

    _badgeCubit?.setCount(0);
    emit(
      state.copyWith(
        items: optimisticItems,
        unreadCount: 0,
        clearFailure: true,
      ),
    );

    final result = await _repository.markAllAsRead();
    if (isClosed) return;

    result.when(
      success: (serverUnread) {
        _badgeCubit?.setCount(serverUnread);
        emit(state.copyWith(unreadCount: serverUnread));
      },
      failure: (failure) {
        _badgeCubit?.setCount(previousUnread);
        emit(
          state.copyWith(
            items: previousItems,
            unreadCount: previousUnread,
            failure: failure,
          ),
        );
      },
    );
  }

  Future<void> deleteNotification(String id) async {
    final previousItems = state.items;
    final previousUnread = state.unreadCount;
    final removed = state.items.where((n) => n.id == id).firstOrNull;
    if (removed == null) return;

    final optimisticItems = state.items
        .where((n) => n.id != id)
        .toList(growable: false);
    final optimisticUnread = removed.isRead
        ? previousUnread
        : (previousUnread - 1).clamp(0, 999);

    _badgeCubit?.setCount(optimisticUnread);
    emit(
      state.copyWith(
        items: optimisticItems,
        unreadCount: optimisticUnread,
        clearFailure: true,
      ),
    );

    final result = await _repository.deleteNotification(id);
    if (isClosed) return;

    result.when(
      success: (serverUnread) {
        _badgeCubit?.setCount(serverUnread);
        emit(state.copyWith(unreadCount: serverUnread));
      },
      failure: (failure) {
        _badgeCubit?.setCount(previousUnread);
        emit(
          state.copyWith(
            items: previousItems,
            unreadCount: previousUnread,
            failure: failure,
          ),
        );
      },
    );
  }

  Future<void> clearAll() async {
    if (state.items.isEmpty) return;

    final previousItems = state.items;
    final previousUnread = state.unreadCount;

    _badgeCubit?.setCount(0);
    emit(state.copyWith(items: const [], unreadCount: 0, clearFailure: true));

    final result = await _repository.clearAll();
    if (isClosed) return;

    result.when(
      success: (_) {},
      failure: (failure) {
        _badgeCubit?.setCount(previousUnread);
        emit(
          state.copyWith(
            items: previousItems,
            unreadCount: previousUnread,
            failure: failure,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('NotificationsCubit disposed');
    return super.close();
  }
}
