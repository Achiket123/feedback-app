import 'package:equatable/equatable.dart';

/// The signed-in device owner, as exposed by the domain layer. The data
/// layer maps the Firebase [User] to this entity so the domain never imports
/// firebase_auth directly.
class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;

  @override
  List<Object?> get props => <Object?>[uid, email, displayName, photoUrl];
}
