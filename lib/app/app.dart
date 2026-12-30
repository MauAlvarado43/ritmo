import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/config.dart';
import '../data/store/store.dart';
import '../devices/devices.dart';
import '../features/auth/gate_screen.dart';
import '../ui/theme/brand.dart';
import '../ui/theme/skin.dart';
import '../ui/widgets/above_system_bar.dart';
import 'home.dart';

class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WidgetsBindingObserver {
  /// The themes of the color they were made with: they change with the gym, not with each log.
  (Color, ThemeData light, ThemeData dark)? _themes;

  (ThemeData, ThemeData) _themesOf(Color brand) {
    if (_themes?.$1 != brand) {
      _themes = (brand, Skin.of(brand, dark: false).theme, Skin.of(brand, dark: true).theme);
    }
    return (_themes!.$2, _themes!.$3);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    store.sync().catchError((_) {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    store.sync().catchError((_) {});
    devices.refresh();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final brand = store.signedIn ? brandColor() : const Color(Config.brand);
      final (light, dark) = _themesOf(brand);
      return MaterialApp(
        title: Config.name,
        debugShowCheckedModeBanner: false,
        themeMode: themeMode(),
        theme: light,
        darkTheme: dark,
        locale: const Locale('es', 'MX'),
        supportedLocales: const [Locale('es', 'MX'), Locale('es')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => AnnotatedRegion(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: context.skin.dark ? Brightness.light : Brightness.dark,
            systemNavigationBarColor: context.skin.bg,
            systemNavigationBarContrastEnforced: false,
            systemNavigationBarIconBrightness: context.skin.dark
                ? Brightness.light
                : Brightness.dark,
          ),
          child: AboveSystemBar(child: child!),
        ),
        home: store.signedIn ? const Home() : const GateScreen(),
      );
    },
  );
}
