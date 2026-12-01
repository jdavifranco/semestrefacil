import 'package:flutter/material.dart';

import 'app.dart';
import 'di/di_setup.dart';
import 'presentation/navigation/navigation_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await configureDependencies();

  runApp(SemestreFacilApp(navigationController: NavigationController()));
}
