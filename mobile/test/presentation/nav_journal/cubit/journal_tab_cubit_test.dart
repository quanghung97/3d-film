import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/presentation/nav_journal/cubit/journal_tab_cubit.dart';

/// The Journal tab's gate state.
///
/// The visit counter is the point of this object: the gate runs async work
/// (a status probe, a modal, a keepalive tick) that can land after the user has
/// already left and come back, and applying a stale result would either expose
/// content the user walked away from or hide content they just unlocked.
void main() {
  group('JournalTabCubit', () {
    test('starts idle with nothing loaded', () {
      final cubit = JournalTabCubit();
      addTearDown(cubit.close);

      expect(cubit.state.phase, JournalTabPhase.idle);
      expect(cubit.state.hasLoaded, isFalse);
      expect(cubit.state.authorized, isFalse);
      expect(cubit.state.concealed, isFalse);
    });

    test('entering returns a fresh visit id and conceals', () {
      final cubit = JournalTabCubit();
      addTearDown(cubit.close);

      final first = cubit.entered();
      final second = cubit.entered();

      expect(second, greaterThan(first));
      expect(cubit.state.phase, JournalTabPhase.idle);
    });

    test('unlocking marks the tab authorized and loaded', () {
      final cubit = JournalTabCubit();
      addTearDown(cubit.close);

      final visit = cubit.entered();
      cubit.unlocked(visit);

      expect(cubit.state.authorized, isTrue);
      expect(cubit.state.concealed, isFalse);
      expect(cubit.state.hasLoaded, isTrue);
    });

    test('a late unlock from an abandoned visit is ignored', () {
      final cubit = JournalTabCubit();
      addTearDown(cubit.close);

      final stale = cubit.entered();
      cubit.entered(); // the user left and came back

      cubit.unlocked(stale);

      // Authorizing here would show journal content for a visit the user has
      // already walked away from.
      expect(cubit.state.authorized, isFalse);
    });

    test('a late dismissal from an abandoned visit is ignored', () {
      final cubit = JournalTabCubit();
      addTearDown(cubit.close);

      final stale = cubit.entered();
      final current = cubit.entered();
      cubit.unlocked(current);

      cubit.dismissed(stale);

      // The newer visit is unlocked; a stale dismissal must not tear it down.
      expect(cubit.state.authorized, isTrue);
      expect(cubit.state.dismissed, isFalse);
    });

    test('dismissing withholds content and asks for the PIN', () {
      final cubit = JournalTabCubit();
      addTearDown(cubit.close);

      final visit = cubit.entered();
      cubit.dismissed(visit);

      expect(cubit.state.dismissed, isTrue);
      expect(cubit.state.authorized, isFalse);
      expect(cubit.state.concealed, isTrue);
      expect(cubit.state.hasLoaded, isFalse);
    });

    test('concealing keeps what was already loaded', () {
      final cubit = JournalTabCubit();
      addTearDown(cubit.close);

      final visit = cubit.entered();
      cubit.unlocked(visit);
      cubit.concealed();

      // Backgrounding withholds the content without discarding it, so a quick
      // return continues the same visit rather than rebuilding from nothing.
      expect(cubit.state.authorized, isFalse);
      expect(cubit.state.concealed, isTrue);
      expect(cubit.state.hasLoaded, isTrue);
    });

    test('leaving invalidates the visit so a late unlock cannot reopen it', () {
      final cubit = JournalTabCubit();
      addTearDown(cubit.close);

      final visit = cubit.entered();
      cubit.left();

      cubit.unlocked(visit);

      expect(cubit.state.authorized, isFalse);
      expect(cubit.state.concealed, isTrue);
    });
  });
}
