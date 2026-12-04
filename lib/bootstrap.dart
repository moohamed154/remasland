import 'dart:developer' as developer;
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:remas_land/app/app.dart';
import 'package:remas_land/app/di/feature_registrations.dart';
import 'package:remas_land/core/config/env_config.dart';
import 'package:remas_land/core/di/injection.dart';
import 'package:remas_land/core/session/session_cubit.dart';

/// Bootstraps global error handlers, DI, persisted Theme/Locale, and initial
/// session check before rendering the first frame (preventing startup flicker).
Future<void> bootstrap(EnvConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    developer.log(
      details.exceptionAsString(),
      name: 'FlutterError',
      stackTrace: details.stack,
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    developer.log(error.toString(), name: 'PlatformError', stackTrace: stack);
    return true;
  };

  await initDependencies(config);
  registerFeatureDependencies();
  await sl<SessionCubit>().checkSession();

  runApp(const RemasLandApp());
}
