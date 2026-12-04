import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CatalogSyncState extends Equatable {
  const CatalogSyncState({this.cartVersion = 0, this.wishlistVersion = 0});

  final int cartVersion;
  final int wishlistVersion;

  @override
  List<Object?> get props => <Object?>[cartVersion, wishlistVersion];
}

/// Cross-feature reactive sync bus notifying Cart, Wishlist, and Profile tabs
/// whenever items are added/removed from another tab.
class CatalogSyncCubit extends Cubit<CatalogSyncState> {
  CatalogSyncCubit() : super(const CatalogSyncState());

  void notifyCartChanged() {
    emit(
      CatalogSyncState(
        cartVersion: state.cartVersion + 1,
        wishlistVersion: state.wishlistVersion,
      ),
    );
  }

  void notifyWishlistChanged() {
    emit(
      CatalogSyncState(
        cartVersion: state.cartVersion,
        wishlistVersion: state.wishlistVersion + 1,
      ),
    );
  }

  void notifyAllChanged() {
    emit(
      CatalogSyncState(
        cartVersion: state.cartVersion + 1,
        wishlistVersion: state.wishlistVersion + 1,
      ),
    );
  }
}
