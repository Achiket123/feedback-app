import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failures.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../../domain/usecases/sign_in_with_google.dart';
import '../../../domain/usecases/sign_out.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this.signInWithGoogle,
    required this.signOut,
    required this.authRepository,
  }) : super(const AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<GoogleSignInRequested>(_onGoogleSignInRequested);
    on<SignOutRequested>(_onSignOutRequested);
  }

  final SignInWithGoogle signInWithGoogle;
  final SignOut signOut;
  final AuthRepository authRepository;

  Future<void> _onAppStarted(
    AppStarted event,
    Emitter<AuthState> emit,
  ) async {
    final user = authRepository.currentUser;
    print("USER: $user");
    if (user != null) {
      emit(AuthAuthenticated(user));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onGoogleSignInRequested(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      print("STARTING: 1");
      final user = await signInWithGoogle();
      print("ERROR: $user");
      emit(AuthAuthenticated(user));
      print("STARTING: 2");
    } on ConfigFailure {
      emit(const AuthNotConfigured());
    } on Failure catch (e) {
      emit(AuthFailure(e.message));
      print("STARTING: 2");
    } catch (_) {
      emit(const AuthFailure('Sign-in failed. Please try again.'));
    }
  }

  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await signOut();
    emit(const AuthUnauthenticated());
  }
}
