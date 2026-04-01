import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_routes.dart';
import 'core/constants/app_strings.dart';
import 'core/services/service_locator.dart';
import 'features/auth/controllers/auth_controller.dart';
import 'features/home/controllers/home_controller.dart';
import 'features/chat/controllers/chat_controller.dart';
import 'features/groups/controllers/groups_controller.dart';
import 'features/qr/controllers/qr_controller.dart';
import 'features/admin/controllers/admin_controller.dart';
import 'features/settings/controllers/settings_controller.dart';
import 'features/notifications/controllers/notification_controller.dart';
import 'services/auth_service.dart';
import 'services/network_monitor.dart';

void main() async {
  // Initialize service locator
  final serviceLocator = ServiceLocator();
  await serviceLocator.initialize();
  
  runApp(const SentrixApp());
}

class SentrixApp extends StatelessWidget {
  const SentrixApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Controllers
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => HomeController()),
        ChangeNotifierProvider(create: (_) => ChatController()),
        ChangeNotifierProvider(create: (_) => GroupsController()),
        ChangeNotifierProvider(create: (_) => QRController()),
        ChangeNotifierProvider(create: (_) => AdminController()),
        ChangeNotifierProvider(create: (_) => SettingsController()),
        ChangeNotifierProvider(create: (_) => NotificationController()),
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => ConnectionStatusProvider()),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: _onGenerateRoute,
        onUnknownRoute: (settings) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(
                child: Text('Route not found'),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Route generator for named routes
  static Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    final uri = Uri.parse(settings.name ?? '');
    
    switch (uri.path) {
      case AppRoutes.splash:
        return MaterialPageRoute(
          builder: (_) => const SizedBox(), // Placeholder
          settings: settings,
        );
      case AppRoutes.login:
        return MaterialPageRoute(
          builder: (_) => const SizedBox(), // Placeholder
          settings: settings,
        );
      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (_) => const SizedBox(), // Placeholder
          settings: settings,
        );
      default:
        return null;
    }
  }
}
