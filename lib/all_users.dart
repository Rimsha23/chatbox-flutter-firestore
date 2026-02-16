import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_firebase_practice/l10n/app_localizations.dart';

import 'package:flutter_firebase_practice/models/req_model.dart';

import 'package:flutter_firebase_practice/static_data.dart';
import 'package:uuid/uuid.dart';

import 'models/usermodel.dart';

class AllUsers extends StatefulWidget {
  final UserModel? user;
  const AllUsers({Key? key, this.user}) : super(key: key);

  @override
  State<AllUsers> createState() => _AllUsersState();
}

class _AllUsersState extends State<AllUsers> {
  List<UserModel> allUsers = [];

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance
              .collection("RimshaUsers")
              .where("userId", isNotEqualTo: StaticData.model!.userId)
              .get();

      setState(() {
        allUsers =
            snapshot.docs
                .map(
                  (doc) =>
                      UserModel.fromMap(doc.data() as Map<String, dynamic>),
                )
                .toList();
      });
    } catch (e) {
      print("Error fetching users: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      body: Container(
        height: height,
        width: width,
        color: Colors.black,
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.only(left: 15, top: 15),
              height: 70,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(width: 0.65, color: Colors.white70),
                    ),
                    child: Icon(Icons.search, color: Colors.white, size: 30),
                  ),
                  Text(
                    AppLocalizations.of(context)!.users,
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.blueAccent,
                    child: Text(
                      widget.user!.name.isNotEmpty == true
                          ? widget.user!.name[0].toUpperCase()
                          : 'G',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 15),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Container(
                  height: height * 0.82,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(45),
                      topRight: Radius.circular(45),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: height * 0.54,
                        margin: EdgeInsets.only(top: 30),
                        child: ListView.builder(
                          itemCount: allUsers.length,
                          itemBuilder: (context, index) {
                            return Container(
                              height: 70,

                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceAround,
                                    children: [
                                      CircleAvatar(
                                        radius: 25,
                                        backgroundColor: const Color.fromARGB(
                                          255,
                                          32,
                                          158,
                                          137,
                                        ),
                                        child: Text(
                                          allUsers[index].name[0]
                                              .toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 30,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 250,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              allUsers[index].name ??
                                                  "Unknown User",
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),

                                            Text(
                                              allUsers[index].email ??
                                                  "Unknown email",
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          var uid = Uuid();
                                          String reqid = uid.v4();

                                          ReqModel model = ReqModel(
                                            senderId: StaticData.model!.userId,
                                            senderName: StaticData.model!.name,
                                            reciverId: allUsers[index].userId,
                                            reciverName: allUsers[index].name,
                                            reqId: reqid,
                                          );

                                          FirebaseFirestore.instance
                                              .collection("Rimsharequests")
                                              .doc(reqid)
                                              .set(model.toMap());
                                        },
                                        child: Icon(Icons.add),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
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
