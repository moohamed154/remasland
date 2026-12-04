import 'package:flutter_bloc/flutter_bloc.dart';

/// Lightweight cross-feature cart badge counter kept in `core/session/`
/// so Home, Categories, and the Navigation Shell stay decoupled.
class CartBadgeCubit extends Cubit<int> {
  CartBadgeCubit({int initialCount = 3}) : super(initialCount);

  void increment([int delta = 1]) => emit(state + delta);

  void decrement([int delta = 1]) => emit((state - delta).clamp(0, 999));

  void setCount(int count) => emit(count.clamp(0, 999));
}
