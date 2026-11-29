import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthSessionRequested extends AuthEvent {
  const AuthSessionRequested();
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested(this.username, this.password);
  final String username, password;
  @override
  List<Object?> get props => [username, password];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error = '',
  });
  final AuthStatus status;
  final AppUser? user;
  final String error;
  AuthState copyWith({
    AuthStatus? status,
    AppUser? user,
    String? error,
    bool clearUser = false,
  }) => AuthState(
    status: status ?? this.status,
    user: clearUser ? null : user ?? this.user,
    error: error ?? this.error,
  );
  @override
  List<Object?> get props => [status, user?.id, error];
}

enum AuthStatus { initial, loading, authenticated, unauthenticated, failure }

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this.service) : super(const AuthState()) {
    on<AuthSessionRequested>((event, emit) async {
      final user = await service.restoreSession();
      emit(
        user == null
            ? const AuthState(status: AuthStatus.unauthenticated)
            : AuthState(status: AuthStatus.authenticated, user: user),
      );
    });
    on<AuthLoginRequested>((event, emit) async {
      emit(state.copyWith(status: AuthStatus.loading, error: ''));
      try {
        final user = await service.login(event.username.trim(), event.password);
        emit(AuthState(status: AuthStatus.authenticated, user: user));
      } catch (e) {
        emit(AuthState(status: AuthStatus.failure, error: _message(e)));
      }
    });
    on<AuthLogoutRequested>((event, emit) async {
      await service.logout();
      emit(const AuthState(status: AuthStatus.unauthenticated));
    });
  }
  final AuthService service;
  String _message(Object error) => error
      .toString()
      .replaceFirst('Exception: ', '')
      .replaceFirst('DioException [bad response]: ', '');
}
