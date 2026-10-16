import 'package:flutter/widgets.dart';

/// App-owned view registry; route predicates are rechecked at notification time.
class ConversationDetailVisibility {
  final _views = <Object, bool Function()>{};

  bool get hasVisibleDetail =>
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
      _views.values.any((visible) => visible());

  void register(Object owner, bool Function() visible) =>
      _views[owner] = visible;
  void unregister(Object owner) => _views.remove(owner);
  void clear() => _views.clear();
}

class ConversationDetailVisibilityScope extends InheritedWidget {
  const ConversationDetailVisibilityScope({
    required this.visibility,
    required super.child,
    super.key,
  });

  final ConversationDetailVisibility visibility;

  static ConversationDetailVisibility? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ConversationDetailVisibilityScope>()
      ?.visibility;

  @override
  bool updateShouldNotify(ConversationDetailVisibilityScope oldWidget) =>
      visibility != oldWidget.visibility;
}

/// Retains the enclosing root shell route above its nested navigator.
class ConversationRootRouteScope extends InheritedWidget {
  const ConversationRootRouteScope({
    required this.route,
    required this.isCurrent,
    required super.child,
    super.key,
  });

  final ModalRoute<dynamic>? route;
  final bool isCurrent;

  static ConversationRootRouteScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ConversationRootRouteScope>();

  @override
  bool updateShouldNotify(ConversationRootRouteScope oldWidget) =>
      route != oldWidget.route || isCurrent != oldWidget.isCurrent;
}
