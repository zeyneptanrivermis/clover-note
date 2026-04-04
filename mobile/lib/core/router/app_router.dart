import 'package:flutter/material.dart';
import '../../../../features/auth/presentation/pages/auth_page.dart';
import '../../../../features/auth/presentation/pages/splash_page.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';

class AppRouter {
  static const String splash = '/';
  static const String auth = '/auth';
  static const String home = '/home';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(
          settings: const RouteSettings(name: splash),
          builder: (_) => const SplashPage(),
        );
      case auth:
        return MaterialPageRoute(
          settings: const RouteSettings(name: auth),
          builder: (_) => const AuthPage(),
        );
      case home:
        return MaterialPageRoute(
          settings: const RouteSettings(name: home),
          builder: (_) => MainWrapper(),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Rota bulunamadı: ${settings.name}'),
            ),
          ),
        );
    }
  }
}








