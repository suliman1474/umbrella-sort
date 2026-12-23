import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'state/app_controller.dart';
import 'theme/lane_palette.dart';
import 'ui/screens/gameplay_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/map_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/shop_screen.dart';
import 'ui/screens/splash_screen.dart';

class UmbrellaSortApp extends StatefulWidget {
  const UmbrellaSortApp({super.key, this.controller});

  final AppController? controller;

  @override
  State<UmbrellaSortApp> createState() => _UmbrellaSortAppState();
}

class _UmbrellaSortAppState extends State<UmbrellaSortApp> with WidgetsBindingObserver {
  late final AppController app;
  bool leaveAsk = false;
  VoidCallback? playBack;

  @override
  void initState() {
    super.initState();
    app = widget.controller ?? AppController();
    app.addListener(_refresh);
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    app.removeListener(_refresh);
    if (widget.controller == null) {
      app.ads.dispose();
      app.audio.dispose();
    }
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      app.persist();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Umbrella Sort',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: LanePalette.gold,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: LanePalette.night,
        useMaterial3: true,
      ),
      home: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          await _onBack();
        },
        child: Scaffold(
          body: Column(
            children: [
              Expanded(child: _screen()),
              if (app.bannerAllowed)
                app.ads.banner(allowed: true) ?? const SizedBox.shrink(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _screen() {
    switch (app.screen) {
      case AppScreen.splash:
        return SplashScreen(app: app);
      case AppScreen.home:
        return Stack(
          children: [
            HomeScreen(app: app),
            if (leaveAsk)
              LeaveAppSheet(
                onYes: () => SystemNavigator.pop(),
                onNo: () => setState(() => leaveAsk = false),
              ),
          ],
        );
      case AppScreen.map:
        return MapScreen(app: app);
      case AppScreen.play:
        return GameplayScreen(
          app: app,
          onBindBack: (handler) => playBack = handler,
        );
      case AppScreen.settings:
        return SettingsScreen(app: app);
      case AppScreen.shop:
        return ShopScreen(app: app);
    }
  }

  Future<void> _onBack() async {
    switch (app.screen) {
      case AppScreen.splash:
        return;
      case AppScreen.home:
        setState(() => leaveAsk = true);
      case AppScreen.play:
        await app.persist();
        playBack?.call();
      case AppScreen.map:
      case AppScreen.settings:
        app.go(app.screen == AppScreen.settings ? app.settingsReturn : AppScreen.home);
      case AppScreen.shop:
        app.go(app.shopReturn);
    }
  }
}
