import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_practice/all_users.dart';
import 'package:flutter_firebase_practice/chat_page.dart';
import 'package:flutter_firebase_practice/models/friend_model.dart';
import 'package:flutter_firebase_practice/requests.dart';
import 'package:flutter_firebase_practice/settings.dart';
import 'package:flutter_firebase_practice/models/usermodel.dart';
import 'package:flutter_firebase_practice/static_data.dart';

class Homepage extends StatefulWidget {
  final UserModel? user;
  const Homepage({Key? key, this.user}) : super(key: key);

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  int _currentIndex = 0;
  PageController _pageController = PageController();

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
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.people), label: "Users"),
            BottomNavigationBarItem(
              icon: Icon(Icons.request_page),
              label: "Requests",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: "Settings",
            ),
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

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance
              .collection("Rimshafriends")
              .where("userId", isEqualTo: StaticData.model!.userId)
              .get();

      setState(() {
        allFriends =
            snapshot.docs
                .map(
                  (doc) =>
                      FriendModel.fromMap(doc.data() as Map<String, dynamic>),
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
                    "Home",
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

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                height: 90,
                padding: EdgeInsets.all(10),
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
                                widget.user!.name!.isNotEmpty == true
                                    ? widget.user!.name![0].toUpperCase()
                                    : 'G',
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 35, left: 38),
                              child: Container(
                                height: 12,
                                width: 12,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                ),
                                child: Icon(Icons.add, size: 8),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'My status',
                          style: TextStyle(fontSize: 13, color: Colors.white),
                        ),
                      ],
                    ),
                    SizedBox(width: 8),
                    for (var i = 0; i <= 12; i++)
                      Row(
                        children: [
                          Column(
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
                                  "$i",
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Text(
                                'User $i',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(width: 10),
                        ],
                      ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: Container(
                margin: EdgeInsets.only(top: 30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(45),
                    topRight: Radius.circular(45),
                  ),
                ),
                child: ListView.builder(
                  itemCount: allFriends.length,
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
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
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
                                  allFriends[index].friendName![0]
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      allFriends[index].friendName ??
                                          "Unknown User",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (_) => ChatScreen(
                                                  friendName:
                                                      allFriends[index]
                                                          .friendName ??
                                                      "Unknown User",
                                                  friendId:
                                                      allFriends[index]
                                                          .friendId ??
                                                      "N/A",
                                                ),
                                          ),
                                        );
                                      },
                                      child: Icon(Icons.message),
                                    ),
                                  ],
                                ),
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
          ],
        ),
      ),
    );
  }
}
