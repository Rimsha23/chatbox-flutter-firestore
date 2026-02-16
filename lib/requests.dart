import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_firebase_practice/l10n/app_localizations.dart';

import 'package:flutter_firebase_practice/models/friend_model.dart';
import 'package:flutter_firebase_practice/models/req_model.dart';

import 'package:flutter_firebase_practice/static_data.dart';
import 'package:uuid/uuid.dart';

import 'models/usermodel.dart';

class Requests extends StatefulWidget {
  final UserModel? user;
  const Requests({Key? key, this.user}) : super(key: key);
  @override
  State<Requests> createState() => _RequestsState();
}

class _RequestsState extends State<Requests> {
  List<ReqModel> requests = [];

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance
              .collection("Rimsharequests")
              .where("reciverId", isEqualTo: StaticData.model!.userId)
              .get();

      setState(() {
        requests =
            snapshot.docs
                .map(
                  (doc) => ReqModel.fromMap(doc.data() as Map<String, dynamic>),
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
                    AppLocalizations.of(context)!.requests,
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
                      widget.user!.name!.isNotEmpty == true
                          ? widget.user!.name![0].toUpperCase()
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
                  child: Container(
                    height: height * 0.54,
                    margin: EdgeInsets.only(top: 30),
                    child: ListView.builder(
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        return Column(
                          children: [
                            Container(
                              height: 60,
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    width: 0.65,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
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
                                          requests[index].senderName![0]
                                              .toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 30,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 270,

                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              requests[index].senderName ??
                                                  "Unknown User",
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              children: [
                                                InkWell(
                                                  onTap: () {
                                                    var uid = Uuid();
                                                    String sendId = uid.v4();
                                                    FriendModel model =
                                                        FriendModel(
                                                          friendId:
                                                              requests[index]
                                                                  .senderId,
                                                          friendName:
                                                              requests[index]
                                                                  .senderName,
                                                          userId:
                                                              requests[index]
                                                                  .reciverId,
                                                          id: sendId,
                                                        );

                                                    FirebaseFirestore.instance
                                                        .collection(
                                                          "Rimshafriends",
                                                        )
                                                        .doc(sendId)
                                                        .set(model.toMap());
                                                    String recId = uid.v4();
                                                    FriendModel model1 =
                                                        FriendModel(
                                                          friendId:
                                                              requests[index]
                                                                  .reciverId,
                                                          friendName:
                                                              requests[index]
                                                                  .reciverName,
                                                          userId:
                                                              requests[index]
                                                                  .senderId,
                                                          id: recId,
                                                        );

                                                    FirebaseFirestore.instance
                                                        .collection(
                                                          "Rimshafriends",
                                                        )
                                                        .doc(recId)
                                                        .set(model1.toMap());

                                                    FirebaseFirestore.instance
                                                        .collection(
                                                          "Rimsharequests",
                                                        )
                                                        .doc(
                                                          requests[index].reqId,
                                                        )
                                                        .delete();
                                                    setState(() {
                                                      requests.removeAt(index);
                                                    });
                                                  },
                                                  child: Text(
                                                    "Accept",
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: Colors.green,
                                                    ),
                                                  ),
                                                ),
                                                InkWell(
                                                  onTap: () {
                                                    FirebaseFirestore.instance
                                                        .collection("requests")
                                                        .doc(
                                                          requests[index].reqId,
                                                        )
                                                        .delete();
                                                    setState(() {
                                                      requests.removeAt(index);
                                                    });
                                                  },
                                                  child: Text(
                                                    "Reject",
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 10),
                          ],
                        );
                      },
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
