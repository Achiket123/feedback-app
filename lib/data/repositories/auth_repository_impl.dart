import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/errors/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl();

  final GoogleSignIn _googleSignIn = GoogleSignIn();

  FirebaseAuth get _auth => FirebaseAuth.instance;

  @override
  AppUser? get currentUser {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return null;
      }
      return _toAppUser(user);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    final stopwatch = Stopwatch()..start();

    void logTime(String message) {
      debugPrint('[GoogleAuth] ${stopwatch.elapsedMilliseconds}ms: $message');
    }

    try {
      logTime('Starting Google sign-in');

      final googleUser = await _googleSignIn.signIn();

      logTime('Google account selection completed');

      if (googleUser == null) {
        throw const AuthenticationFailure(
          'Google sign-in was cancelled.',
        );
      }

      final googleAuth = await googleUser.authentication;

      logTime('Google token retrieval completed');
      logTime('Access token available: ${googleAuth.accessToken != null}');
      logTime('ID token available: ${googleAuth.idToken != null}');

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      logTime('Firebase credential created');

      final userCredential = await _auth.signInWithCredential(credential);

      logTime('Firebase authentication completed');

      final user = userCredential.user;

      if (user == null) {
        throw const AuthenticationFailure(
          'Google sign-in failed. Please try again.',
        );
      }

      final appUser = _toAppUser(user);

      logTime('App user conversion completed');

      return appUser;
    } on Failure {
      rethrow;
    } on FirebaseAuthException catch (e, stackTrace) {
      logTime('Firebase error: ${e.code} - ${e.message}');
      debugPrintStack(stackTrace: stackTrace);

      throw AuthenticationFailure(
        e.message ?? 'Authentication failed. Please try again.',
      );
    } catch (e, stackTrace) {
      logTime('Unexpected error: $e');
      debugPrintStack(stackTrace: stackTrace);

      throw const AuthenticationFailure(
        'Google sign-in failed. Please try again.',
      );
    } finally {
      stopwatch.stop();
      debugPrint(
        '[GoogleAuth] Total duration: ${stopwatch.elapsedMilliseconds}ms',
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (_) {
      // Sign-out is best-effort; the UI treats the user as signed out anyway.
    }
  }

  AppUser _toAppUser(User user) {
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }
}
