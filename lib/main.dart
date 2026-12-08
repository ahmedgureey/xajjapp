import 'package:flutter/widgets.dart';

import 'app.dart';
import 'bootstrap.dart';
import 'navigation/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await bootstrap();
  runApp(HagahaApp(services: services, initialLocation: AppRoutes.splash));
}
