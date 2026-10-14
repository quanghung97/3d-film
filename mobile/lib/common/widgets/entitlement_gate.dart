import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';

/// Optionally refreshes the payment entitlement and reports when it is ready.
///
/// Ask surfaces use this to wait for a server-authoritative quota and any
/// screen-specific data. Routes that rely on the send endpoint's quota check
/// can skip the entry refresh.
///
/// [builder] receives false while the refresh is in flight and true once it
/// settles, whether it succeeded or failed.
class EntitlementGate extends StatefulWidget {
  /// Creates a gate that can refresh entitlement when it is first shown.
  const EntitlementGate({
    required this.builder,
    this.alsoWaitFor = true,
    this.refreshOnEntry = true,
    super.key,
  });

  /// Builds the gated subtree. `isReady` is false while entitlement loads.
  final Widget Function(BuildContext context, bool isReady) builder;

  /// An extra precondition, for a screen that must also wait on its own data.
  ///
  /// Conversation detail passes "the conversation has loaded" so the composer
  /// is not enabled before there is a thread to send into.
  final bool alsoWaitFor;

  /// Whether to fetch the latest quota when this gate is first shown.
  final bool refreshOnEntry;

  @override
  State<EntitlementGate> createState() => _EntitlementGateState();
}

class _EntitlementGateState extends State<EntitlementGate> {
  @override
  void initState() {
    super.initState();
    // After the first frame so the enclosing route is mounted before the BLoC
    // emits into it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.refreshOnEntry) return;
      context.read<AuthBloc>().add(
        const AuthEvent.entitlementRefreshRequested(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRefreshing = context.select(
      (AuthBloc bloc) => bloc.state.isRefreshingEntitlement,
    );
    final hasQuota = context.select(
      (AuthBloc bloc) => bloc.state.paymentState != null,
    );

    return widget.builder(
      context,
      widget.alsoWaitFor &&
          (!widget.refreshOnEntry || (hasQuota && !isRefreshing)),
    );
  }
}
