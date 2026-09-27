import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';

part 'user_profile_event.dart';
part 'user_profile_state.dart';
part 'user_profile_bloc.freezed.dart';

@injectable
class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  UserProfileBloc(this._userRepository) : super(const UserProfileState()) {
    on<UserProfileStarted>(_onStarted);
    on<UserProfileGetUser>(_onGetUser);
  }

  final IUserRepository _userRepository;

  void _onStarted(UserProfileStarted event, Emitter<UserProfileState> emit) {
    final user = event.initialUser;
    if (user == null) {
      add(const UserProfileEvent.getUser());

      return;
    }

    emit(state.copyWith(status: AppBlocStatus.success, user: user));

    if (event.needFetch) {
      add(const UserProfileEvent.getUser());
    }
  }

  Future<void> _onGetUser(
    UserProfileGetUser event,
    Emitter<UserProfileState> emit,
  ) async {
    emit(state.copyWith(status: AppBlocStatus.loading, error: null));

    try {
      final user = await _userRepository.fetchMe();

      emit(state.copyWith(status: AppBlocStatus.success, user: user));
    } on AppFailure catch (error) {
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    }
  }
}
