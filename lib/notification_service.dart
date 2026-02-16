import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_firebase_practice/chat_page.dart';
import 'package:flutter_firebase_practice/main.dart' show navigatorKey;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
   WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final service = NotificationService();
  await service.showNotification(message);
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;


  Future<void> initialize() async {

    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    print("User granted permission: ${settings.authorizationStatus}");

 
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
        InitializationSettings(android: androidInit);

        final androidChannel = const AndroidNotificationChannel(
  'high_importance_channel',
  'Chat Notifications',
  description: 'Notifications for chat messages',
  importance: Importance.max,
);

await flutterLocalNotificationsPlugin
    .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
    ?.createNotificationChannel(androidChannel);


    await flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        if (response.payload != null) {
          final data = jsonDecode(response.payload!);
          _handleNotificationTap(data);
        }
      },
    );

 
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      showNotification(message);
    });

   
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  _handleNotificationTap(message.data); 
});


  
   
  }


  Future<void> showNotification(RemoteMessage message) async {
  final data = message.data;

  bool isMessageNotification = data.containsKey('senderId') &&
      data.containsKey('senderName') &&
      data.containsKey('messageType') &&
      data.containsKey('text');

  String title;
  String body;

  if (isMessageNotification) {
    
    String senderName = data['senderName'] ?? "Unknown";
    String messageType = data['messageType'] ?? "text";
    String text = data['text'] ?? "";

    switch (messageType) {
      case "text":
        body = text.isNotEmpty
            ? "${text.length > 20 ? text.substring(0, 20) + '...' : text}"
            : "";
        break;
      case "img":
        body = "sent a photo";
        break;
      case "video":
        body = "sent a video";
        break;
      case "pdf":
        body = "sent a pdf";
        break;
      case "location":
        body = "shared a location";
        break;
      case "live location":
        body = "is sharing live location";
        break;
      default:
        body = text.length > 20 ? text.substring(0, 20) + '...' : text;
    }

    title = "$senderName : ";

  } else {
   
      title = message.notification?.title ?? data['title'] ?? "Notification";
  body = message.notification?.body ?? data['body'] ?? "";
  }

  final ByteArrayAndroidBitmap largeIcon = ByteArrayAndroidBitmap(
    (await rootBundle.load('assets/images/logo.png')).buffer.asUint8List(),
  );

  final androidDetails = AndroidNotificationDetails(
    'high_importance_channel',
    'Notifications',
    channelDescription: isMessageNotification
        ? 'Chat messages'
        : 'Reminders & Broadcasts',
    importance: Importance.max,
    priority: Priority.high,
    styleInformation: BigTextStyleInformation(body),
    icon: '@mipmap/ic_launcher',
    largeIcon: largeIcon,
  );

  final notificationDetails = NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(
    DateTime.now().millisecondsSinceEpoch ~/ 1000,
    title,
    body,
    notificationDetails,
    payload: jsonEncode(data),
  );

  
  if (isMessageNotification) {
    _handleNotificationTap(data);
  }
}

void _handleNotificationTap(Map<String, dynamic> data) {
  if (data['senderId'] != null && data['senderName'] != null) {
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          friendId: data['senderId'],
          friendName: data['senderName'],
        ),
      ),
    );
  }
}
}