import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messenger/business/applicants_bloc.dart';
import 'package:messenger/business/auth_bloc.dart';
import 'package:messenger/models/applicant.dart';
import 'package:messenger/repositories/applicants_repository.dart';
import 'package:messenger/repositories/settings_repository.dart';

// --- Events ---

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class SettingsStarted extends SettingsEvent {
  const SettingsStarted(this.initialDarkMode);

  final bool initialDarkMode;

  @override
  List<Object?> get props => [initialDarkMode];
}

class DarkModeToggled extends SettingsEvent {
  const DarkModeToggled();
}

class DisplayNameChanged extends SettingsEvent {
  const DisplayNameChanged(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

// --- State ---

class SettingsState extends Equatable {
  const SettingsState({this.darkMode = false});

  final bool darkMode;

  SettingsState copyWith({bool? darkMode}) {
    return SettingsState(darkMode: darkMode ?? this.darkMode);
  }

  @override
  List<Object?> get props => [darkMode];
}

// --- Bloc ---

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc({
    required SettingsRepository settingsRepository,
    required ApplicantsRepository applicantsRepository,
    required AuthBloc authBloc,
    required ApplicantsBloc applicantsBloc,
  })  : _settingsRepository = settingsRepository,
        _applicantsRepository = applicantsRepository,
        _authBloc = authBloc,
        _applicantsBloc = applicantsBloc,
        super(const SettingsState()) {
    on<SettingsStarted>(_onStarted);
    on<DarkModeToggled>(_onDarkModeToggled);
    on<DisplayNameChanged>(_onDisplayNameChanged);
  }

  final SettingsRepository _settingsRepository;
  final ApplicantsRepository _applicantsRepository;
  final AuthBloc _authBloc;
  final ApplicantsBloc _applicantsBloc;

  void _onStarted(SettingsStarted event, Emitter<SettingsState> emit) {
    emit(SettingsState(darkMode: event.initialDarkMode));
  }

  Future<void> _onDarkModeToggled(
    DarkModeToggled event,
    Emitter<SettingsState> emit,
  ) async {
    final next = !state.darkMode;
    await _settingsRepository.saveDarkMode(next);
    emit(state.copyWith(darkMode: next));
  }

  Future<void> _onDisplayNameChanged(
    DisplayNameChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final current = _authBloc.state.currentApplicant;
    if (current == null) return;
    final updated = Applicant()
      ..id = current.id
      ..storageId = current.storageId
      ..name = event.name
      ..email = current.email;
    await _applicantsRepository.upsert(updated);
    _applicantsBloc.add(ApplicantUpserted(updated));
    _authBloc.add(AuthApplicantUpdated(updated));
  }
}