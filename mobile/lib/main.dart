import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'config/app_routes.dart';
import 'core/helpers/auth_storage.dart';
import 'core/helpers/notifications.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthStorage.init();
  if (AuthStorage.isLoggedIn) {
    await Notifications.init();
  }
  runApp(const RouteMateApp());
}

class RouteMateApp extends StatelessWidget {
  const RouteMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'RouteMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AuthStorage.isLoggedIn ? Routes.home : Routes.phone,
      getPages: AppPages.pages,
    );
  }
}
