import 'package:flutter_bloc/flutter_bloc.dart';

/// Shared app-wide Cubit tracking the live unread notifications badge count
/// displayed on the bell icon in `AppBrandHeader`.
class NotificationBadgeCubit extends Cubit<int> {
  NotificationBadgeCubit({int initialCount = 2}) : super(initialCount);

  void setCount(int count) {
    final safe = count < 0 ? 0 : count;
    if (safe != state) emit(safe);
  }

  void clear() {
    if (state != 0) emit(0);
  }
}
