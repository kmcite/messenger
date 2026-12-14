import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messenger/business/applicants_bloc.dart';
import 'package:messenger/models/applicant.dart';
import 'package:messenger/repositories/applicants_repository.dart';

// --- Events ---

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthEmailChanged extends AuthEvent {
  const AuthEmailChanged(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

class AuthPasswordChanged extends AuthEvent {
  const AuthPasswordChanged(this.password);

  final String password;

  @override
  List<Object?> get props => [password];
}

class AuthSubmitted extends AuthEvent {
  const AuthSubmitted();
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthApplicantUpdated extends AuthEvent {
  const AuthApplicantUpdated(this.applicant);

  final Applicant applicant;

  @override
  List<Object?> get props => [applicant];
}

// --- State ---

class AuthState extends Equatable {
  const AuthState({
    this.loading = false,
    this.email = '',
    this.password = '',
    this.currentApplicant,
  });

  final bool loading;
  final String email;
  final String password;
  final Applicant? currentApplicant;

  bool get authenticated => currentApplicant != null;

  AuthState copyWith({
    bool? loading,
    String? email,
    String? password,
    Applicant? currentApplicant,
    bool clearApplicant = false,
  }) {
    return AuthState(
      loading: loading ?? this.loading,
      email: email ?? this.email,
      password: password ?? this.password,
      currentApplicant: clearApplicant
          ? null
          : (currentApplicant ?? this.currentApplicant),
    );
  }

  @override
  List<Object?> get props =>
      [loading, email, password, currentApplicant];
}

// --- Bloc ---

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._applicantsRepository, this._applicantsBloc)
      : super(const AuthState()) {
    on<AuthEmailChanged>(_onEmailChanged);
    on<AuthPasswordChanged>(_onPasswordChanged);
    on<AuthSubmitted>(_onSubmitted);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthApplicantUpdated>(_onApplicantUpdated);
  }

  final ApplicantsRepository _applicantsRepository;
  final ApplicantsBloc _applicantsBloc;

  void _onEmailChanged(AuthEmailChanged event, Emitter<AuthState> emit) {
    emit(state.copyWith(email: event.email));
  }

  void _onPasswordChanged(AuthPasswordChanged event, Emitter<AuthState> emit) {
    emit(state.copyWith(password: event.password));
  }

  Future<void> _onSubmitted(
    AuthSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(loading: true));
    await Future<void>.delayed(const Duration(seconds: 2));

    final email = state.email.trim();
    if (email.isEmpty) {
      emit(state.copyWith(loading: false));
      return;
    }

    final existing = await _applicantsRepository.byEmail(email);
    final Applicant session;
    if (existing != null) {
      session = existing;
    } else {
      session = Applicant()
        ..name = _nameFromEmail(email)
        ..email = email;
      await _applicantsRepository.add(session);
    }

    _applicantsBloc.add(const ApplicantsReloaded());
    emit(state.copyWith(loading: false, currentApplicant: session));
  }

  void _onLogout(AuthLogoutRequested event, Emitter<AuthState> emit) {
    emit(state.copyWith(clearApplicant: true));
  }

  void _onApplicantUpdated(
    AuthApplicantUpdated event,
    Emitter<AuthState> emit,
  ) {
    if (state.currentApplicant?.id != event.applicant.id) return;
    emit(state.copyWith(currentApplicant: event.applicant));
  }

  String _nameFromEmail(String email) {
    final local = email.split('@').first.trim();
    if (local.isEmpty) return 'User';
    return local;
  }
}