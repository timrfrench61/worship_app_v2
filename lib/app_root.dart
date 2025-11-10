import 'package:flutter/material.dart';
import 'app_router.dart';
import 'app_theme.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import 'package:flutter/widgets.dart';

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure formatting utilities are initialized with the current theme
    FormattingUtils.init(context);
    return MaterialApp(
      title: 'Worship App',
      theme: AppTheme.defaultTheme,
      routes: AppRouter.routes,
      initialRoute: '/',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [routeObserver],
    );

  }
}