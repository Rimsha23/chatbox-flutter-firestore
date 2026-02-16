import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter/material.dart';
import 'package:flutter_firebase_practice/l10n/app_localizations.dart';
import 'package:flutter_firebase_practice/models/usermodel.dart';
import 'package:uuid/uuid.dart';

class CreateAccount extends StatefulWidget {
  const CreateAccount({super.key});

  @override
  State<CreateAccount> createState() => _CreateAccountState();
}

class _CreateAccountState extends State<CreateAccount> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _emailExists = false;
  bool _passwordsMismatch = false;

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
                 AppLocalizations.of(context)!.signUpWithEmail,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            SizedBox(height: 5),
            Container(
              padding: EdgeInsets.only(left: 30, right: 30),
              height: 40,
              child: Text(
                AppLocalizations.of(context)!.welcomeSignup,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: const Color.fromARGB(255, 171, 171, 171),
                ),
              ),
            ),
            SizedBox(height: 25),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.75,
              child: TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.name,
                  alignLabelWithHint: true,
                  floatingLabelBehavior: FloatingLabelBehavior.always,

                  labelStyle: TextStyle(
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
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.yourEmail,
                  alignLabelWithHint: true,
                  errorText: _emailExists ? "Email is already in use" : null,
                  floatingLabelBehavior: FloatingLabelBehavior.always,

                  labelStyle: TextStyle(
                    // ignore: dead_code
                    color: _emailExists ? Colors.red : Color(0xFF24786D),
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
                    color: _passwordsMismatch ? Colors.red : Color(0xFF24786D),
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
                controller: _confirmPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText:AppLocalizations.of(context)!.confirmPassword,
                  alignLabelWithHint: true,
                  floatingLabelBehavior: FloatingLabelBehavior.always,

                  labelStyle: TextStyle(
                    color: _passwordsMismatch ? Colors.red : Color(0xFF24786D),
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
                setState(() {
                  _passwordsMismatch =
                      _passwordController.text !=
                      _confirmPasswordController.text;
                });

                var snapshot =
                    await FirebaseFirestore.instance
                        .collection("Users")
                        .where("email", isEqualTo: _emailController.text)
                        .get();

                setState(() {
                  _emailExists = snapshot.docs.isNotEmpty;
                });

                if (!_emailExists && !_passwordsMismatch) {
                  var uid = Uuid();
                  String userid = uid.v4();
                  print(userid);
                  UserModel model = UserModel(
                    email: _emailController.text,
                    name: _nameController.text,
                    password: _passwordController.text,
                    userId: userid,
                  );
                  FirebaseFirestore.instance
                      .collection("RimshaUsers")
                      .doc(userid)
                      .set(model.toMap());
                }
              },
              child: Container(
                height: 48,
                margin: EdgeInsets.only(left: 30, right: 30),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Color(0xFFF3F6F6),
                ),
                child: Center(
                  child: Text(
                    AppLocalizations.of(context)!.signup,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF797C7B),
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
