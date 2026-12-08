import 'package:equatable/equatable.dart';

enum UserRole { customer, owner }

class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.photoUrl,
    this.isPhoneVerified = false,
    this.gender,
    this.dateOfBirth,
    this.role = UserRole.customer,
    this.ownerShopId,
  });

  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? photoUrl;
  final bool isPhoneVerified;

  /// Optional demographic details, collected once at sign-up.
  final String? gender;
  final DateTime? dateOfBirth;

  /// Shop-owner accounts see the admin panel instead of the customer shell.
  final UserRole role;

  /// Set only when [role] is [UserRole.owner] — the shop this account manages.
  final String? ownerShopId;

  bool get isOwner => role == UserRole.owner;

  AppUser copyWith({
    String? name,
    String? phone,
    String? photoUrl,
    bool? isPhoneVerified,
    String? gender,
    DateTime? dateOfBirth,
  }) => AppUser(
    id: id,
    name: name ?? this.name,
    email: email,
    phone: phone ?? this.phone,
    photoUrl: photoUrl ?? this.photoUrl,
    isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
    gender: gender ?? this.gender,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    role: role,
    ownerShopId: ownerShopId,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    phone,
    gender,
    dateOfBirth,
    role,
    ownerShopId,
  ];
}
