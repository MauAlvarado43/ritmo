import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'core/local.dart';
import 'data/store/store.dart';
import 'devices/devices.dart';
import 'ui/body/body_map.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Future.wait([initializeDateFormatting('es'), BodyShapes.load(), store.open()]);
  await prepareLocal();
  runApp(const App());
  devices.start();
}
