import 'package:equatable/equatable.dart';

/// A store-admin identity, kept entirely separate from [AppUser] (customer
/// accounts) so admin and customer sessions never mix on the same device.
class AdminUser extends Equatable {
  const AdminUser({required this.id, required this.name, required this.email});

  final String id;
  final String name;
  final String email;

  @override
  List<Object?> get props => [id, name, email];
}