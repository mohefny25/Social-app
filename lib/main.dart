import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:social_app/core/utils/app_logger.dart';
import 'package:social_app/features/home/presentation/screens/layout_screen.dart';
import 'package:social_app/features/authentication/presentation/screens/login_screen.dart';
import 'package:social_app/core/cache/cache_helper.dart';
import 'package:social_app/core/constants/constants.dart';

import 'firebase_options.dart';
import 'my_app.dart';

/// Handles FCM messages received while the app is terminated/background.
///
/// Runs in a separate isolate, so it must not touch the widget tree
/// (no `BuildContext`, no SnackBars). Logging only.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage msg) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  AppLogger.debug('Background message: ${msg.data}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  FirebaseMessaging.onMessage.listen((msg) {
    AppLogger.debug('Foreground message: ${msg.data}');
  });
  FirebaseMessaging.onMessageOpenedApp.listen((msg) {
    AppLogger.debug('App opened from message: ${msg.data}');
  });

  final token = await FirebaseMessaging.instance.getToken();
  AppLogger.debug('FCM token: $token');

  await FirebaseAuth.instance.setLanguageCode('en');
  await CacheHelper.init();
  uId = CacheHelper.getData(key: 'uId');

  MyApp.widget = (uId != null && uId!.isNotEmpty)
      ? const LayoutScreen()
      : LoginScreen();

  runApp(const MyApp());
}
