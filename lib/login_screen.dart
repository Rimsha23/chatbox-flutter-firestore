import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_practice/auth_service.dart';
import 'package:flutter_firebase_practice/homepage.dart';
import 'package:flutter_firebase_practice/l10n/app_localizations.dart';
import 'package:flutter_firebase_practice/static_data.dart';
import 'package:flutter_firebase_practice/models/usermodel.dart';
import 'package:shared_preferences/shared_preferences.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _errorMessage;
 Future<void> setDataToSF ([String? userId]) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString('action', userId!);
 }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.only(left: 30, right: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 35),
            InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: Icon(Icons.arrow_back),
            ),
            SizedBox(height: 40),
            SizedBox(
              height: 40,
              child: Center(
                child: Text(
                  AppLocalizations.of(context)!.signInWithEmail,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            SizedBox(height: 5),
            Container(
              padding: EdgeInsets.only(left: 30, right: 30),
              height: 40,
              child: Text(
               AppLocalizations.of(context)!.welcomeText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: const Color.fromARGB(255, 171, 171, 171),
                ),
              ),
            ),
            SizedBox(height: 25),
            Center(
              child: SizedBox(
                height: 50,
                width: 185,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    InkWell(
                      child: Container(
                        height: 45,
                        width: 45,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(width: 1, color: Colors.black),
                        ),
                        child: Stack(
                          children: [
                            Container(
                              margin: EdgeInsets.all(10),
                              height: 35,
                              width: 35,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                image: DecorationImage(
                                  image: AssetImage(
                                    'assets/images/facebook.png',
                                  ),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        AuthService.signInWithGoogle(context: context);
                      },
                      child: Container(
                        height: 45,
                        width: 45,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(width: 1, color: Colors.black),
                        ),
                        child: Stack(
                          children: [
                            Container(
                              margin: EdgeInsets.all(10),
                              height: 35,
                              width: 35,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,

                                image: DecorationImage(
                                  image: AssetImage('assets/images/google.png'),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      child: Container(
                        height: 45,
                        width: 45,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(width: 1, color: Colors.black),
                        ),
                        child: Stack(
                          children: [
                            Container(
                              margin: EdgeInsets.all(10),
                              height: 35,
                              width: 35,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                image: DecorationImage(
                                  image: AssetImage('assets/images/apple.png'),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 25),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.75,
              child: TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.yourEmail,
                  alignLabelWithHint: true,

                  floatingLabelBehavior: FloatingLabelBehavior.always,

                  labelStyle: TextStyle(
                    // ignore: dead_code
                    color: Color(0xFF24786D),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: const Color.fromARGB(255, 205, 204, 204),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30.0),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.75,
              child: TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.password,
                  alignLabelWithHint: true,
                  floatingLabelBehavior: FloatingLabelBehavior.always,

                  labelStyle: TextStyle(
                    // ignore: dead_code
                    color: Color(0xFF24786D),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: const Color.fromARGB(255, 205, 204, 204),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30.0),
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Colors.red, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ),

            // ElevatedButton(
            //   onPressed: () {
            //     // var uid = Uuid();
            //     // String userid = uid.v4();
            //     // print(userid);
            //     // UserModel model = UserModel(
            //     //   email: _emailController.text,
            //     //   name: _nameController.text,
            //     //   number: _numberController.text,
            //     //   password: _passwordController.text,
            //     //   userId: userid,
            //     // );
            //     // FirebaseFirestore.instance
            //     //     .collection("Users")
            //     //     .doc(userid)
            //     //     .set(model.toMap());
            //     // FirebaseAuth.instance.createUserWithEmailAndPassword(
            //     //   email: _emailController.text,
            //     //   password: _passwordController.text,
            //     // );
            //   },
            //   child: const Text('Create Account'),
            // ),
            InkWell(
              onTap: () async {
                QuerySnapshot snapshot =
                    await FirebaseFirestore.instance
                        .collection('RimshaUsers')
                        .where("email", isEqualTo: _emailController.text)
                        .where("password", isEqualTo: _passwordController.text)
                        .get();
                if (snapshot.docs.isEmpty) {
                  setState(() {
                    _errorMessage = AppLocalizations.of(context)!.invalidEmailPassword;
                  });
                } else {
                  UserModel model = UserModel.fromMap(
                    snapshot.docs[0].data() as Map<String, dynamic>,
                  );
                  print(model);
                  StaticData.model = model;
                 setDataToSF(model.userId);
                  setState(() {
                    _errorMessage = null;
                  });
                  
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Homepage(user: model),
                    ),
                  );
                }
              },
              child: Container(
                height: 48,
                margin: EdgeInsets.only(left: 30, right: 30),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Color(0xFF24786D),
                ),
                child: Center(
                  child: Text(
                   AppLocalizations.of(context)!.login,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
