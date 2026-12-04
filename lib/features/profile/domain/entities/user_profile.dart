import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.points,
    required this.ordersCount,
    required this.wishlistCount,
    required this.addressLabel,
    required this.addressLine,
    this.avatarBase64,
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final int points;
  final int ordersCount;
  final int wishlistCount;
  final String addressLabel;
  final String addressLine;
  final String? avatarBase64;

  bool get hasAvatar => avatarBase64 != null && avatarBase64!.isNotEmpty;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'RL';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    email,
    phone,
    points,
    ordersCount,
    wishlistCount,
    addressLabel,
    addressLine,
    avatarBase64,
  ];
}

class ProfileOrderSummary extends Equatable {
  const ProfileOrderSummary({
    required this.id,
    required this.total,
    required this.status,
    required this.itemCount,
    required this.paymentLabel,
    this.createdAt,
  });

  final String id;
  final int total;
  final String status;
  final int itemCount;
  final String paymentLabel;
  final String? createdAt;

  @override
  List<Object?> get props => <Object?>[
    id,
    total,
    status,
    itemCount,
    paymentLabel,
    createdAt,
  ];
}
