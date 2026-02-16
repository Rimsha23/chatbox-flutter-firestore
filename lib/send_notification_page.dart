import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_practice/static_data.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;


final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

class SendNotificationPage extends StatefulWidget {
  const SendNotificationPage({Key? key}) : super(key: key);

  @override
  State<SendNotificationPage> createState() => _SendNotificationPageState();
}

class _SendNotificationPageState extends State<SendNotificationPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  DateTime? _scheduledTime;
  bool isBroadcast = false;
  bool isSending = false;

  
  @override
  void initState() {
    super.initState();
    tz.initializeTimeZones();
  }

  Future<void> pickScheduledTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    if (pickedDate != null) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (pickedTime != null) {
        setState(() {
          _scheduledTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  Future<void> sendNotification() async {
  if (_titleController.text.isEmpty || _bodyController.text.isEmpty) {
    print("[DEBUG] Title or Body is empty");
    return;
  }

  setState(() => isSending = true);

  String title = _titleController.text.trim();
  String body = _bodyController.text.trim();
  String? senderId = StaticData.model!.userId;


  print("[DEBUG] Sending notification: title='$title', body='$body', senderId='$senderId'");

  if (isBroadcast) {
    print("[DEBUG] Broadcast mode ON");
    final usersSnapshot =
        await FirebaseFirestore.instance.collection('RimshaUsers').get();

    List<String> tokens = [];
    for (var doc in usersSnapshot.docs) {
      final token = doc['fcmToken'];
      if (token != null) {
        tokens.add(token);
        print("[DEBUG] Adding token for user ${doc.id}: $token");
      } else {
        print("[DEBUG] No token for user ${doc.id}");
      }
    }

    print("[DEBUG] Total tokens to send: ${tokens.length}");

    

    try {
      final response = await http.post(
        Uri.parse("http://192.168.1.70:3000/broadcastNotification"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "tokens": tokens,
          "title": title,
          "body": body,
        }),
      );
      print("[DEBUG] Server response: ${response.statusCode}, ${response.body}");
    } catch (e) {
      print("[DEBUG] Error sending broadcast notification: $e");
    }

  } else {
    print("[DEBUG] Reminder mode ON for sender $senderId");
    final senderDoc = await FirebaseFirestore.instance
        .collection('RimshaUsers')
        .doc(senderId)
        .get();
    final token = senderDoc['fcmToken'];

    if (token == null) {
      print("[DEBUG] No FCM token found for sender");
      setState(() => isSending = false);
      return;
    }

    

    if (_scheduledTime != null && _scheduledTime!.isAfter(DateTime.now())) {
      print("[DEBUG] Scheduling local notification at $_scheduledTime");
      await flutterLocalNotificationsPlugin.zonedSchedule(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        tz.TZDateTime.from(_scheduledTime!, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel',
            'Reminders & Broadcasts',
            channelDescription: 'Scheduled reminders',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } else {
      print("[DEBUG] Sending instant notification via server to token $token");
      try {
        final response = await http.post(
          Uri.parse("http://192.168.1.70:3000/sendReminder"),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({"token": token, "title": title, "body": body}),
        );
        print("[DEBUG] Server response: ${response.statusCode}, ${response.body}");
      } catch (e) {
        print("[DEBUG] Error sending reminder: $e");
      }
    }
  }

  setState(() {
    isSending = false;
    _titleController.clear();
    _bodyController.clear();
    _scheduledTime = null;
  });

  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text("Notification sent!")));
  print("[DEBUG] Finished sendNotification()");
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Send Notification")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(labelText: "Title", labelStyle: TextStyle(color: Colors.teal)),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _bodyController,
              decoration: InputDecoration(labelText: "Body",  labelStyle: TextStyle(color: Colors.teal)),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Checkbox(
                  value: isBroadcast,
                  onChanged: (val) {
                    setState(() => isBroadcast = val ?? false);
                  },
                ),
                Text("Broadcast (all users)")
              ],
            ),
            if (!isBroadcast)
              ElevatedButton(
                onPressed: pickScheduledTime,
                child: Text(_scheduledTime == null
                    ? "Pick Reminder Time"
                    : "Scheduled: ${_scheduledTime!.toLocal()}" ,style: TextStyle(color: Colors.teal)),
              ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: isSending ? null : sendNotification,
              child: isSending
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text("Send Notification", style: TextStyle(color: Colors.blueAccent),),
            )
          ],
        ),
      ),
    );
  }
}
