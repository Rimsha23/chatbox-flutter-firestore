import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_practice/homepage.dart';
import 'package:flutter_firebase_practice/language_page.dart';
import 'package:flutter_firebase_practice/models/usermodel.dart';
import 'package:flutter_firebase_practice/static_data.dart';
import 'package:shared_preferences/shared_preferences.dart';



class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
   initState()  {
    super.initState();
  
getDatafromSF();
    
    
  }
  Future<void> getDatafromSF() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? userId = prefs.getString('action');

    if (userId != null) {
      // User already logged in
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('RimshaUsers')
          .where('userId', isEqualTo: userId)
          .get();

      if (snapshot.docs.isNotEmpty) {
        UserModel model = UserModel.fromMap(
          snapshot.docs[0].data() as Map<String, dynamic>,
        );
        StaticData.model = model;

       
        await Future.delayed(const Duration(seconds: 2));

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Homepage(user: model)),
        );
        return;
      }
    }

    await Future.delayed(const Duration(seconds: 2));
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LanguagePage()),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  height: 60,
                  color: Color(0xFF24786D),
                ),
                SizedBox(width: 10),
                Image.asset(
                  'assets/images/text.png',
                  height: 60,
                  color: Colors.black,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

