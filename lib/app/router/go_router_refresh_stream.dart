import 'dart:async';

import 'package:flutter/foundation.dart';

/// Adapts any [Stream] (such as `SessionCubit.stream`) into a [Listenable]
/// so `GoRouter.refreshListenable` re-evaluates route guards automatically.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
