import '../entities/app_user.dart';

abstract class AuthRepository {
  AppUser? get currentUser;

  Future<AppUser> signInWithGoogle();

  Future<void> signOut();
}
