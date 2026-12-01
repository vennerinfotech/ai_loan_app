// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' as m_ui;
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'firebase_options.dart';
import 'services/notification_service.dart';
import 'services/network_controller.dart';
import 'screens/splash_screen.dart';
import 'theme/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set status bar to transparent with dark icons
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark, // Dark icons for Android
      statusBarBrightness: Brightness.light, // Dark icons for iOS
    ),
  );

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Set background messaging handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Initialize Notification Service (permissions, channels, listeners)
  await NotificationService.instance.initialize();

  // Initialize Network Connectivity Controller
  Get.put(NetworkController(), permanent: true);

  runApp(const FinsphereApp());
}

class FinsphereApp extends StatelessWidget {
  const FinsphereApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark, // Dark icons for Android
        statusBarBrightness: Brightness.light, // Dark icons for iOS
      ),
      child: GetMaterialApp(
        title: 'Finsphere.AI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        themeMode: ThemeMode.light,
        scrollBehavior: const _AppScrollBehavior(),
        defaultTransition: Transition.noTransition,
        transitionDuration: Duration.zero,
        localizationsDelegates: const [
          m_ui.DefaultMaterialLocalizations.delegate,
        ],
        builder: (context, child) {
          return SkeletonizerConfig(
            data: const SkeletonizerConfigData(),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}

/// Applies Android-style clamping scroll physics across all platforms (including iOS)
/// to disable iOS bounce/overscroll and match Android pull-to-refresh behavior.
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const ClampingScrollPhysics();
  }
}
