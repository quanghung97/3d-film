import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';

class CommonBlocListener {
  const CommonBlocListener._();

  static void handle({
    required BuildContext context,
    required AppBlocStatus status,
    VoidCallback? onSuccess,
    VoidCallback? onFailure,
  }) {
    if (status.isLoading) {
      AppLoading.show();
      return;
    }

    AppLoading.dismiss(context);

    if (status.isSuccess) {
      onSuccess?.call();
    } else if (status.isFailure) {
      onFailure?.call();
    }
  }
}
