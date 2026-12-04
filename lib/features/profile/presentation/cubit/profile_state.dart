import 'package:equatable/equatable.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/features/profile/domain/entities/user_profile.dart';

enum ProfileStatus { initial, loading, success, failure }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.profile,
    this.orders = const <ProfileOrderSummary>[],
    this.isSaving = false,
    this.isSigningOut = false,
    this.failure,
  });

  final ProfileStatus status;
  final UserProfile? profile;
  final List<ProfileOrderSummary> orders;
  final bool isSaving;
  final bool isSigningOut;
  final AppFailure? failure;

  ProfileState copyWith({
    ProfileStatus? status,
    UserProfile? profile,
    List<ProfileOrderSummary>? orders,
    bool? isSaving,
    bool? isSigningOut,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return ProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      orders: orders ?? this.orders,
      isSaving: isSaving ?? this.isSaving,
      isSigningOut: isSigningOut ?? this.isSigningOut,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    profile,
    orders,
    isSaving,
    isSigningOut,
    failure,
  ];
}
