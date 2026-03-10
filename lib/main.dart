import 'package:flutter/material.dart';
import 'core/security/app_lifecycle.dart';
import 'screens/lock/lock_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VaultGalleryApp());
}

final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey<NavigatorState>();

class VaultGalleryApp extends StatelessWidget {
  const VaultGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: AppLifecycleHandler(
        child: const LockScreen(),
      ),  
    );

  }
}
