import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'journal_pin_setup_event.dart';
part 'journal_pin_setup_state.dart';

class JournalPinSetupBloc
    extends Bloc<JournalPinSetupEvent, JournalPinSetupState> {
  JournalPinSetupBloc() : super(JournalPinSetupInitial()) {
    on<JournalPinSetupEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
