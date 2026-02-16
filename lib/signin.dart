import 'package:flutter/material.dart';
import 'package:flutter_firebase_practice/auth_service.dart';
import 'package:flutter_firebase_practice/create_account.dart';
import 'package:flutter_firebase_practice/l10n/app_localizations.dart';
import 'package:flutter_firebase_practice/login_screen.dart';

class Signin extends StatefulWidget {
  const Signin({Key? key}) : super(key: key);

  @override
  _SignInState createState() => _SignInState();
}

class _SignInState extends State<Signin> {
  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Container(width: width, height: height, color: Colors.black),
        
            Container(
              width: double.infinity,
              height: double.infinity,
              alignment: Alignment.topRight,
              child: Image.asset(
                "assets/images/ellipsis.png",
                fit: BoxFit.contain,
              ),
            ),
        
            Container(
              padding: EdgeInsets.only(top: 15),
              width: width,
              height: height,
              child: Column(
                children: [
                  SizedBox(
                    height: 40,
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/logo.png',
                            height: 20,
                            color: Colors.white,
                          ),
                          Image.asset(
                            'assets/images/text.png',
                            height: 15,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 35),
                  Container(
                    height: 312,
                    padding: EdgeInsets.only(left: 40, right: 20),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            'Connect \nfriends',
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w300,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'easily & \nquickly',
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 45,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 15),
                          Text(
                            AppLocalizations.of(context)!.appDescription,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: Colors.white38,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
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
                              border: Border.all(width: 1, color: Colors.white),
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
                              border: Border.all(width: 1, color: Colors.white),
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
                                      image: AssetImage(
                                        'assets/images/google.png',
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
                          child: Container(
                            height: 45,
                            width: 45,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(width: 1, color: Colors.white),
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
                                        'assets/images/apple.png',
                                      ),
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
                  SizedBox(height: 15),
                  Container(
                    height: 20,
                    padding: EdgeInsets.only(bottom: 5),
                    margin: EdgeInsets.only(right: 40, left: 40),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 120,
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                width: 1,
                                color: Color(0xFFCDD1D0),
                              ),
                            ),
                          ),
                        ),
                        Text(
                          AppLocalizations.of(context)!.or,
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFFCDD1D0),
                          ),
                        ),
                        Container(
                          width: 120,
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                width: 1,
                                color: Color(0xFFCDD1D0),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 25),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (builder) => CreateAccount()),
                      );
                    },
                    child: Container(
                      height: 48,
                      margin: EdgeInsets.only(left: 35, right: 35),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.white,
                      ),
                      child: Center(
                        child: Text(
                          AppLocalizations.of(context)!.signUpWithEmail,
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Container(
                    height: 25,
                    width: 205,
                    padding: EdgeInsets.only(left: 25, right: 25),
                    child: Row(
                      children: [
                        Text(
                         AppLocalizations.of(context)!.existingAccount,
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (builder) => LoginScreen(),
                              ),
                            );
                          },
                          child: Text(
                             AppLocalizations.of(context)!.login,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
