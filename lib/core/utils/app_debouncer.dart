import 'dart:async';

import 'package:flutter/foundation.dart';

/// Delays rapid callbacks (e.g., search input typing) to avoid spamming the server.
class AppDebouncer {
  AppDebouncer({this.delay = const Duration(milliseconds: 450)});

  final Duration delay;
  Timer? _timer;

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    cancel();
  }
}
