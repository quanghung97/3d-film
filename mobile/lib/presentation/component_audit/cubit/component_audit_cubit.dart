import 'package:flutter_bloc/flutter_bloc.dart';

/// Whether the gallery renders its previews on the dark app ground or the
/// light one, toggled from the app bar.
class ComponentAuditBackdropCubit extends Cubit<bool> {
  ComponentAuditBackdropCubit() : super(false);

  void toggle() => emit(!state);
}

/// The selected index of a demo that drives a stateless component (the nav
/// bar, the card-select list). The gallery owns the selection because the
/// components themselves are controlled.
class ComponentAuditSelectionCubit extends Cubit<int> {
  ComponentAuditSelectionCubit() : super(0);

  void select(int index) => emit(index);
}

/// The two independent checkbox values in the `AppCheckbox` demo.
class ComponentAuditCheckboxCubit extends Cubit<({bool first, bool second})> {
  ComponentAuditCheckboxCubit() : super((first: false, second: true));

  void setFirst({required bool value}) =>
      emit((first: value, second: state.second));

  void setSecond({required bool value}) =>
      emit((first: state.first, second: value));
}
