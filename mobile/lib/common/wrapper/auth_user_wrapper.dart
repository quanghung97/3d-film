import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

typedef AuthUserBuilder =
    Widget Function(BuildContext context, UserEntity user);

class AuthUserWrapper extends StatelessWidget {
  const AuthUserWrapper({required this.builder, super.key});

  final AuthUserBuilder builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) => previous.user != current.user,
      builder: (context, state) {
        final user = state.user;
        return builder(context, user ?? UserEntity.empty());
      },
    );
  }
}
