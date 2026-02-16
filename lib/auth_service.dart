import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_practice/homepage.dart';
import 'package:flutter_firebase_practice/models/usermodel.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static Future<dynamic> signInWithGoogle({
    required BuildContext context,
  }) async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();

      await googleSignIn.signOut();

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      if (userCredential.user != null) {
        // Create a UserModel from Google info
        UserModel model = UserModel(
          userId: userCredential.user!.uid,
          name: userCredential.user!.displayName ?? 'No Name',
          email: userCredential.user!.email ?? 'No Email',
          password: '', // optional, you can leave empty
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Homepage(user: model)),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Google Sign-In failed: $e")));
    }
  }
}
