import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/constants/app_constants.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/blocker/blocker_screen.dart';
import 'features/permissions/permissions_screen.dart';
import 'features/settings/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.getInstance();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.light),
  );

  // Check if onboarding has been completed before
  final onboardingDone = storage.getBool(kOnboardingDoneKey) ?? false;

  // Parse initial route from app arguments (used by BlockerActivity)
  final initialRoute = _parseInitialRoute(onboardingDone);

  runApp(DetoxApp(initialRoute: initialRoute));
}

String _parseInitialRoute(bool onboardingDone) {
  if (!onboardingDone) {
    return '/onboarding';
  }
  return '/';
}

class DetoxApp extends StatelessWidget {
  final String initialRoute;

  const DetoxApp({super.key, this.initialRoute = '/'});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Detox Digital',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: initialRoute,
      onGenerateRoute: (settings) {
        final name = settings.name ?? '/';

        // Handle blocker route with package query param
        if (name.startsWith('/blocker')) {
          final uri = Uri.parse(name);
          final packageName = uri.queryParameters['package'] ?? '';
          final appName = uri.queryParameters['name'] ?? packageName;
          return MaterialPageRoute(
            builder: (_) =>
                BlockerScreen(packageName: packageName, appName: appName.isNotEmpty ? appName : packageName),
          );
        }

        switch (name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const DashboardScreen());
          case '/onboarding':
            return MaterialPageRoute(builder: (_) => const PermissionsScreen(isOnboarding: true));
          case '/permissions':
            return MaterialPageRoute(builder: (_) => const PermissionsScreen());
          case '/settings':
            return MaterialPageRoute(builder: (_) => const SettingsScreen());
          default:
            return MaterialPageRoute(builder: (_) => const DashboardScreen());
        }
      },
    );
  }
}
