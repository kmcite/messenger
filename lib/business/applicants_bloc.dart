import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messenger/models/applicant.dart';
import 'package:messenger/repositories/applicants_repository.dart';

// --- Events ---

abstract class ApplicantsEvent extends Equatable {
  const ApplicantsEvent();

  @override
  List<Object?> get props => [];
}

class ApplicantsStarted extends ApplicantsEvent {
  const ApplicantsStarted();
}

class ApplicantsReloaded extends ApplicantsEvent {
  const ApplicantsReloaded();
}

class ApplicantAdded extends ApplicantsEvent {
  const ApplicantAdded(this.applicant);

  final Applicant applicant;

  @override
  List<Object?> get props => [applicant];
}

class ApplicantRemoved extends ApplicantsEvent {
  const ApplicantRemoved(this.applicant);

  final Applicant applicant;

  @override
  List<Object?> get props => [applicant];
}

class ApplicantUpserted extends ApplicantsEvent {
  const ApplicantUpserted(this.applicant);

  final Applicant applicant;

  @override
  List<Object?> get props => [applicant];
}

// --- State ---

class ApplicantsState extends Equatable {
  const ApplicantsState({this.applicants = const []});

  final List<Applicant> applicants;

  ApplicantsState copyWith({List<Applicant>? applicants}) {
    return ApplicantsState(applicants: applicants ?? this.applicants);
  }

  @override
  List<Object?> get props => [applicants];
}

// --- Bloc ---

class ApplicantsBloc extends Bloc<ApplicantsEvent, ApplicantsState> {
  ApplicantsBloc(this._repository) : super(const ApplicantsState()) {
    on<ApplicantsStarted>(_onStarted);
    on<ApplicantsReloaded>(_onReloaded);
    on<ApplicantAdded>(_onAdded);
    on<ApplicantRemoved>(_onRemoved);
    on<ApplicantUpserted>(_onUpserted);
  }

  final ApplicantsRepository _repository;

  Future<void> _onStarted(
    ApplicantsStarted event,
    Emitter<ApplicantsState> emit,
  ) async {
    emit(ApplicantsState(applicants: await _repository.getAll()));
  }

  Future<void> _onReloaded(
    ApplicantsReloaded event,
    Emitter<ApplicantsState> emit,
  ) async {
    emit(ApplicantsState(applicants: await _repository.getAll()));
  }

  Future<void> _onAdded(
    ApplicantAdded event,
    Emitter<ApplicantsState> emit,
  ) async {
    await _repository.add(event.applicant);
    emit(ApplicantsState(applicants: await _repository.getAll()));
  }

  Future<void> _onRemoved(
    ApplicantRemoved event,
    Emitter<ApplicantsState> emit,
  ) async {
    await _repository.remove(event.applicant);
    emit(ApplicantsState(applicants: await _repository.getAll()));
  }

  Future<void> _onUpserted(
    ApplicantUpserted event,
    Emitter<ApplicantsState> emit,
  ) async {
    await _repository.upsert(event.applicant);
    emit(ApplicantsState(applicants: await _repository.getAll()));
  }
}