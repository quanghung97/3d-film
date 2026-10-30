import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/onboarding/entities/onboarding_signature.dart';
import 'package:astara/domain/onboarding/i_first_glimpse_repository.dart';

typedef FirstGlimpseState = ({
  AppBlocStatus status,
  List<OnboardingSignature> signatures,
});

/// Route-owned read state. No reading is retained beyond this account's route.
class FirstGlimpseCubit extends Cubit<FirstGlimpseState> {
  FirstGlimpseCubit(this._repository)
    : super((status: AppBlocStatus.initial, signatures: const []));
  final IFirstGlimpseRepository _repository;

  Future<void> load() async {
    if (state.status == AppBlocStatus.loading || isClosed) return;
    emit((status: AppBlocStatus.loading, signatures: const []));
    try {
      final signatures = await _repository.getSignatures();
      if (isClosed) return;
      emit((status: AppBlocStatus.success, signatures: signatures));
    } on AppFailure {
      if (isClosed) return;
      emit((status: AppBlocStatus.failure, signatures: const []));
    }
  }
}
