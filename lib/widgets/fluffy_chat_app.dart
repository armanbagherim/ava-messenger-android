import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fluffychat/config/routes.dart';
import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/config/themes.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/widgets/app_lock.dart';
import 'package:fluffychat/widgets/theme_builder.dart';
import '../utils/custom_scroll_behaviour.dart';
import 'matrix.dart';

class FluffyChatApp extends StatelessWidget {
  final Widget? testWidget;
  final List<Client> clients;
  final String? pincode;
  final SharedPreferences store;

  const FluffyChatApp({
    super.key,
    this.testWidget,
    required this.clients,
    required this.store,
    this.pincode,
  });

  static bool gotInitialLink = false;

  static final GoRouter router = GoRouter(
    routes: AppRoutes.routes,
    debugLogDiagnostics: true,
  );

  @override
  Widget build(BuildContext context) {
    return ThemeBuilder(
      builder: (context, themeMode, primaryColor) {
        // 👇 Theme واقعی که MaterialApp استفاده می‌کند
        final lightTheme = FluffyThemes.buildTheme(
          context,
          Brightness.light,
          primaryColor,
        );
        final darkTheme = FluffyThemes.buildTheme(
          context,
          Brightness.dark,
          primaryColor,
        );

        // ================= FONT DEBUG LOG =================
        debugPrint('================ FONT DEBUG =================');
        debugPrint(
          'LIGHT  bodyLarge.fontFamily: ${lightTheme.textTheme.bodyLarge?.fontFamily}',
        );
        debugPrint(
          'LIGHT  bodyMedium.fontFamily: ${lightTheme.textTheme.bodyMedium?.fontFamily}',
        );
        debugPrint(
          'LIGHT  labelLarge.fontFamily: ${lightTheme.textTheme.labelLarge?.fontFamily}',
        );

        debugPrint(
          'DARK   bodyLarge.fontFamily: ${darkTheme.textTheme.bodyLarge?.fontFamily}',
        );
        debugPrint(
          'DARK   bodyMedium.fontFamily: ${darkTheme.textTheme.bodyMedium?.fontFamily}',
        );
        debugPrint(
          'DARK   labelLarge.fontFamily: ${darkTheme.textTheme.labelLarge?.fontFamily}',
        );
        debugPrint('============================================');
        // =================================================

        return MaterialApp.router(
          title: AppSettings.applicationName.value,
          themeMode: themeMode,
          theme: lightTheme,
          darkTheme: darkTheme,
          scrollBehavior: CustomScrollBehavior(),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: const [Locale('fa', 'IR')],
          routerConfig: router,
          builder: (context, child) => AppLockWidget(
            pincode: pincode,
            clients: clients,
            child: Matrix(
              clients: clients,
              store: store,
              child: testWidget ?? child,
            ),
          ),
        );
      },
    );
  }
}
