import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixhomebusiness/l10n/l10n.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:fixhomebusiness/Constant/appTheme.dart';
import 'package:fixhomebusiness/Constant/appRoutes.dart';
import 'package:fixhomebusiness/Constant/sizeConfig.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fixhomebusiness/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fixhomebusiness/Services/Providers/userProvider.dart';
import 'package:fixhomebusiness/Services/Providers/localeProvider.dart';
import 'package:fixhomebusiness/Services/Providers/themeProviders.dart';
import 'package:fixhomebusiness/Services/Providers/servicesProvider.dart';
import 'package:fixhomebusiness/Services/ServiceLogic/NotificationServices.dart';


Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  final enabled = await NotificationService.getStatus();
  if (enabled) {
    await NotificationService.showLocalNotification(message);
  }
}

// Request FCM permission
Future<void> requestFCMPermission() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  print("FCM Permission: ${settings.authorizationStatus}");
}

// Setup FCM listeners
void setupFCMListeners() {
  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    final enabled = await NotificationService.getStatus();
    if (enabled) {
      await NotificationService.showLocalNotification(message);
    } else {
      print("Notifications are disabled, skipping.");
    }
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
    final enabled = await NotificationService.getStatus();
    if (enabled) {
      await NotificationService.showLocalNotification(message);
    }
  });

  FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) async {
    if (message != null) {
      final enabled = await NotificationService.getStatus();
      if (enabled) {
        await NotificationService.showLocalNotification(message);
      }
    }
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Initialize local notifications
  await NotificationService.init();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await requestFCMPermission();
  setupFCMListeners();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BusinessUserProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()..loadSavedLocale()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => RequestProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        return OrientationBuilder(
          builder: (context, orientation) {
            SizeConfig.init(context);
            final themeProvider = Provider.of<ThemeProvider>(context);

            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'FixHome',
              theme: AppThemes.lightTheme,
              darkTheme: AppThemes.darkTheme,
              themeMode: themeProvider.themeMode,
              initialRoute: Routes.splash,
              routes: AppPages.routes,
              supportedLocales: L10n.all,
              locale: localeProvider.locale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
            );
          },
        );
      },
    );
  }
}
