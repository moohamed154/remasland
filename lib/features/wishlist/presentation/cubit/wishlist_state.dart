import 'package:equatable/equatable.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/features/wishlist/domain/entities/wishlist_item.dart';

enum WishlistStatus { initial, loading, success, failure }

/// Immutable [Equatable] state for the Wishlist screen.
class WishlistState extends Equatable {
  const WishlistState({
    this.status = WishlistStatus.initial,
    this.items = const <WishlistItem>[],
    this.activeFilter = WishlistFilter.all,
    this.failure,
  });

  final WishlistStatus status;
  final List<WishlistItem> items;
  final WishlistFilter activeFilter;
  final AppFailure? failure;

  List<WishlistItem> get filteredItems {
    return switch (activeFilter) {
      WishlistFilter.all => items,
      WishlistFilter.offers =>
        items.where((item) => item.isOffer).toList(growable: false),
      final filter =>
        items.where((item) => item.category == filter).toList(growable: false),
    };
  }

  int countFor(WishlistFilter filter) {
    return switch (filter) {
      WishlistFilter.all => items.length,
      WishlistFilter.offers => items.where((item) => item.isOffer).length,
      final f => items.where((item) => item.category == f).length,
    };
  }

  WishlistState copyWith({
    WishlistStatus? status,
    List<WishlistItem>? items,
    WishlistFilter? activeFilter,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return WishlistState(
      status: status ?? this.status,
      items: items ?? this.items,
      activeFilter: activeFilter ?? this.activeFilter,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, items, activeFilter, failure];
}
