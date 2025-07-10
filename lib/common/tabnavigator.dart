// lib/common/tabNavigator.dart

import 'package:flutter/material.dart';

class TabNavigator extends StatelessWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget initialPage;

  const TabNavigator({
    super.key,
    required this.navigatorKey,
    required this.initialPage,
  });

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      onGenerateRoute: (RouteSettings settings) {
        return MaterialPageRoute(
          settings: settings,
          builder: (context) => initialPage,
        );
      },
    );
  }
}