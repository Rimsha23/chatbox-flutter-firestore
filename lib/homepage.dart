import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_practice/all_users.dart';
import 'package:flutter_firebase_practice/chat_page.dart';
import 'package:flutter_firebase_practice/components/incoming_call_screen.dart';
import 'package:flutter_firebase_practice/l10n/app_localizations.dart';
import 'package:flutter_firebase_practice/models/friend_model.dart';
import 'package:flutter_firebase_practice/requests.dart';
import 'package:flutter_firebase_practice/settings.dart';
import 'package:flutter_firebase_practice/models/usermodel.dart';
import 'package:flutter_firebase_practice/signaling.dart';
import 'package:flutter_firebase_practice/static_data.dart';

class Homepage extends StatefulWidget {
  final UserModel? user;
  const Homepage({Key? key, this.user}) : super(key: key);

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> with WidgetsBindingObserver {
  int _currentIndex = 0;
  PageController _pageController = PageController();
 final signaling = Signaling();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    saveTokenToDatabase();
  
  final currentUserId = StaticData.model!.userId; 

  FirebaseFirestore.instance
      .collection('RimshaCalls')
      .where('receiverId', isEqualTo: currentUserId)
      .where('callStatus', isEqualTo: 'ringing')
      .where('isEnded', isEqualTo: false)
      .snapshots()
      .listen((snapshot) {
    if (snapshot.docs.isNotEmpty) {
      final callData = snapshot.docs.first.data();
      final roomId = callData['roomId'];
      final callerName = callData['callerName'];
      final isVideo = callData['isVideo'] ?? true;

 
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => IncomingCallScreen(
            callerName: callerName,
            roomId: roomId,
            isVideo: isVideo,
          ),
        ),
      );
    }
  });

  
    _setUserStatus(true);

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      saveTokenToDatabase(newToken);
    });
  }

  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (widget.user == null) return;

    if (state == AppLifecycleState.resumed) {
      _setUserStatus(true);
    } else {
      _setUserStatus(false);
    }
  }

 
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _setUserStatus(false);
    super.dispose();
  }


  Future<void> _setUserStatus(bool isOnline) async {
    if (widget.user == null || widget.user!.userId == null) return;

    await FirebaseFirestore.instance
        .collection("RimshaUsers")
        .doc(widget.user!.userId)
        .update({
      "isActive": isOnline,
      
    });
  }

  Future<void> saveTokenToDatabase([String? token]) async {
    token ??= await FirebaseMessaging.instance.getToken();
    if (StaticData.model != null) {
      await FirebaseFirestore.instance
          .collection("RimshaUsers")
          .doc(StaticData.model!.userId)
          .set({"fcmToken": token}, SetOptions(merge: true));
      print("FCM Token saved: $token");
    }
  }



  @override
  Widget build(BuildContext context) {
   
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: [
          HomeScreen(user: widget.user),
          AllUsers(user: widget.user),
          Requests(user: widget.user),
          Settingspage(user: widget.user),
        ],
      ),
      bottomNavigationBar: SizedBox(
        height: 90,
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          showUnselectedLabels: true,
          onTap: (index) {
            _pageController.jumpToPage(index);
          },
          selectedItemColor: Colors.blueAccent,
          unselectedItemColor: Colors.grey,
          items: [
            BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: AppLocalizations.of(context)!.home),
            BottomNavigationBarItem(
                icon: Icon(Icons.people),
                label: AppLocalizations.of(context)!.users),
            BottomNavigationBarItem(
                icon: Icon(Icons.request_page),
                label: AppLocalizations.of(context)!.requests),
            BottomNavigationBarItem(
                icon: Icon(Icons.settings),
                label: AppLocalizations.of(context)!.settings),
          ],
        ),
      ),
    );
  }
   
}



class HomeScreen extends StatefulWidget {
  final UserModel? user;
  const HomeScreen({Key? key, this.user}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<FriendModel> allFriends = [];

  Map<String, bool> onlineStatus = {};

  final Map<String, StreamSubscription<DocumentSnapshot>> _statusSubscriptions = {};

  @override
  void initState() {
    super.initState();
   
    fetchUsers();

 
  
  }

  @override
  void dispose() {
   
    for (var sub in _statusSubscriptions.values) {
      sub.cancel();
    }
    _statusSubscriptions.clear();
    super.dispose();
  }

  Future<void> saveTokenToDatabase([String? token]) async {
    token ??= await FirebaseMessaging.instance.getToken();
    if (StaticData.model != null) {
      await FirebaseFirestore.instance
          .collection("RimshaUsers")
          .doc(StaticData.model!.userId)
          .set({"fcmToken": token}, SetOptions(merge: true));
      debugPrint("FCM Token saved: $token");
    }
  }

  Future<void> fetchUsers() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection("Rimshafriends")
          .where("userId", isEqualTo: StaticData.model!.userId)
          .get();

      List<FriendModel> friends = snapshot.docs
          .map((doc) => FriendModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      setState(() {
        allFriends = friends;
      });

    
      for (var friend in friends) {
        final friendId = friend.friendId;
        if (friendId != null && friendId.isNotEmpty) {
          _startListeningToFriendStatus(friendId);
        }
      }
    } catch (e) {
      debugPrint("Error fetching users: $e");
    }
  }

  void _startListeningToFriendStatus(String friendId) {

    final sub = FirebaseFirestore.instance
        .collection("RimshaUsers")
        .doc(friendId)
        .snapshots()
        .listen((doc) {
      if (!mounted) return;
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final isOnline = (data['isActive'] == true);
     
        if (onlineStatus[friendId] != isOnline) {
          setState(() {
            onlineStatus[friendId] = isOnline;
          });
        }
      } else {
        if (onlineStatus[friendId] != false) {
          setState(() {
            onlineStatus[friendId] = false;
          });
        }
      }
    }, onError: (err) {
      debugPrint("Status listen error for $friendId: $err");
    });

    _statusSubscriptions[friendId] = sub;
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Container(
        height: height,
        width: width,
        color: Colors.black,
        child: Column(
          children: [
    
            Container(
              padding: const EdgeInsets.only(left: 15, top: 15),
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
                    AppLocalizations.of(context)!.home,
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.blueAccent,
                    child: Text(
                      widget.user?.name?.isNotEmpty == true
                          ? widget.user!.name![0].toUpperCase()
                          : 'G',
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

           
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                height: 90,
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    Column(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 25,
                              backgroundColor: Colors.blueAccent,
                              child: Text(
                                widget.user?.name.isNotEmpty == true
                                    ? widget.user!.name![0].toUpperCase()
                                    : 'G',
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(top: 35, left: 38),
                              child: SizedBox(
                                height: 12,
                                width: 12,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.add, size: 8),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          AppLocalizations.of(context)!.myStatus,
                          style: const TextStyle(fontSize: 13, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                  
                    for (var i = 0; i <= 6; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 25,
                              backgroundColor: const Color.fromARGB(255, 32, 158, 137),
                              child: Text(
                                "$i",
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Text(
                              '${AppLocalizations.of(context)!.user} $i',
                              style: const TextStyle(fontSize: 13, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),

     
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(top: 30),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(45),
                    topRight: Radius.circular(45),
                  ),
                ),
                child: ListView.builder(
                  itemCount: allFriends.length,
                  itemBuilder: (context, index) {
                    final friend = allFriends[index];
                    final friendId = friend.friendId ?? '';
                    final isOnline = onlineStatus[friendId] == true;

                    return Column(
                      children: [
                        Container(
                          height: 70,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(width: 0.65, color: Colors.grey),
                            ),
                          ),
                          child: Row(
                            children: [
                             
                              Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 25,
                                    backgroundColor: const Color.fromARGB(255, 32, 158, 137),
                                    child: Text(
                                      (friend.friendName != null && friend.friendName!.isNotEmpty)
                                          ? friend.friendName![0].toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  if (isOnline)
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        width: 14,
                                        height: 14,
                                        decoration: BoxDecoration(
                                          color: Colors.green,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 2),
                                        ),
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(width: 16),

                              
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                   
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ChatScreen(
                                          friendName: friend.friendName ?? "Unknown User",
                                          friendId: friend.friendId ?? "N/A",
                                        ),
                                      ),
                                    );
                                  },
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        friend.friendName ?? "Unknown User",
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                     
                                    ],
                                  ),
                                ),
                              ),

                          
                              IconButton(
                                icon: const Icon(Icons.message),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ChatScreen(
                                        friendName: friend.friendName ?? "Unknown User",
                                        friendId: friend.friendId ?? "N/A",
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
