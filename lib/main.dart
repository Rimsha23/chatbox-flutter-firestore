
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_firebase_practice/l10n/app_localizations.dart';
import 'package:flutter_firebase_practice/notification_service.dart';
import 'package:flutter_firebase_practice/splash_screen.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final notificationService = NotificationService();
  await notificationService.initialize();
  RemoteMessage? initialMessage =
      await FirebaseMessaging.instance.getInitialMessage();

  if (initialMessage != null) {
    notificationService.showNotification(initialMessage);
  }

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  runApp(
    Sizer(
      builder: (context, orientation, deviceType) {
        return MyApp();
      },
    ),
  );
}
    class LocaleProvider with ChangeNotifier {
      Locale _locale = const Locale('en');

      Locale get locale => _locale;

      void setLocale(Locale newLocale) {
        if (_locale != newLocale) {
          _locale = newLocale;
          notifyListeners();
        }
      }
    }
class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;

  void setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),

    
      locale: _locale,
      supportedLocales: const [
        Locale('en'),
        Locale('ur'),
        Locale('ar'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}


void setAppLanguage(BuildContext context, Locale locale) {
  final state = context.findAncestorStateOfType<_MyAppState>();
  state?.setLocale(locale);
}
