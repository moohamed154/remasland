import 'package:remas_land/bootstrap.dart';
import 'package:remas_land/core/config/env_config.dart';

Future<void> main() async {
  await bootstrap(EnvConfig.fromEnvironment());
}
