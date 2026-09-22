import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

part 'interpretation_deep_dive_bloc.freezed.dart';
part 'interpretation_deep_dive_event.dart';
part 'interpretation_deep_dive_state.dart';

/// Owns the current Home life-map deep-dive read.
@injectable
class InterpretationDeepDiveBloc
    extends Bloc<InterpretationDeepDiveEvent, InterpretationDeepDiveState> {
  InterpretationDeepDiveBloc(this._repository)
    : super(const InterpretationDeepDiveState()) {
    on<InterpretationDeepDiveStarted>(_onStarted);
    on<InterpretationDeepDiveRefreshed>(_onRefreshed);
    on<InterpretationDeepDiveDomainChanged>(_onDomainChanged);
  }

  final IInterpretationRepository _repository;
  var _requestVersion = 0;

  Future<void> _onStarted(
    InterpretationDeepDiveStarted event,
    Emitter<InterpretationDeepDiveState> emit,
  ) async {
    if (state.isBusy && state.domain == event.domain) return;
    if (state.hasData && state.domain == event.domain) return;
    await _load(emit, domain: event.domain);
  }

  Future<void> _onRefreshed(
    InterpretationDeepDiveRefreshed event,
    Emitter<InterpretationDeepDiveState> emit,
  ) => _load(emit, domain: event.domain, isRefresh: true);

  Future<void> _onDomainChanged(
    InterpretationDeepDiveDomainChanged event,
    Emitter<InterpretationDeepDiveState> emit,
  ) => _load(emit, domain: event.domain);

  Future<void> _load(
    Emitter<InterpretationDeepDiveState> emit, {
    required InterpretationDomain domain,
    bool isRefresh = false,
  }) async {
    final requestVersion = ++_requestVersion;
    final keepCurrentInterpretation = state.domain == domain;
    emit(
      state.copyWith(
        status: isRefresh && keepCurrentInterpretation
            ? AppBlocStatus.refreshing
            : AppBlocStatus.loading,
        domain: domain,
        interpretation: keepCurrentInterpretation ? state.interpretation : null,
      ),
    );

    try {
      final interpretation = await _repository.getDeepDive(domain: domain);
      if (emit.isDone || requestVersion != _requestVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          domain: domain,
          interpretation: interpretation,
        ),
      );
    } on ApiException {
      if (emit.isDone || requestVersion != _requestVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          domain: domain,
          interpretation: keepCurrentInterpretation
              ? state.interpretation
              : null,
        ),
      );
    }
  }
}
