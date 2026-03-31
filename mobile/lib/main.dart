import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart'; // Prod'da açılacak
import 'core/network/dio_client.dart';
import 'core/network/signalr_service.dart';
import 'core/services/push_notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_manager.dart';
import 'core/theme/app_colors.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
import 'features/auth/presentation/pages/auth_page.dart';
import 'features/auth/presentation/pages/splash_screen.dart';
import 'features/navigation/presentation/pages/main_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp(); // Prod'da açılacak (google-services.json gerektirir)
  DioClient.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeManager(),
      builder: (context, _) {
        return MaterialApp(
          title: 'CloverNote',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeManager().themeMode,
          home: const SplashGate(),
          routes: {
            '/home': (context) => MainWrapper(),
            '/auth': (context) => const AuthPage(),
          },
        );
      },
    );
  }
}

/// Uygulama açılışında token kontrolü yapar.
/// Token varsa → ana sayfa, yoksa → auth ekranı.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _isChecking = true;
  bool _isAuthenticated = false;
  bool _isAnimationFinished = false;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final controller = AuthController();
    final result = await controller.tryAutoLogin();

    // Authenticate olmuşsa SignalR ve Push Notification bağlantılarını başlat
    if (result && mounted) {
      SignalRService.instance.connect();
      // PushNotificationService.instance.initialize(context); // Prod'da açılacak
    }

    if (mounted) {
      setState(() {
        _isAuthenticated = result;
        _isChecking = false;
      });
    }

    controller.dispose();
  }

  void _onAnimationFinish() {
    setState(() {
      _isAnimationFinished = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAnimationFinished) {
      return SplashScreen(
        onFinish: _onAnimationFinish,
      );
    }

    if (_isChecking) {
       // Typically, the 2-second animation is longer than the token check. 
       // If not, we show a background while it finishes.
       return Scaffold(
         backgroundColor: AppColors.lightPrimary,
         body: Center(
           child: CircularProgressIndicator(color: Colors.white),
         ),
       );
    }

    return _isAuthenticated ? MainWrapper() : const AuthPage();
  }
}
