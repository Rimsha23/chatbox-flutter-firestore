import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:flutter/material.dart';
import 'package:flutter_firebase_practice/audio_controllers.dart';
import 'package:flutter_firebase_practice/audio_message_bubble.dart';
import 'package:flutter_firebase_practice/models/message_model.dart';
import 'package:flutter_firebase_practice/pdf_viewer_screen.dart';
import 'package:flutter_firebase_practice/static_data.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record_mp3_plus/record_mp3_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:video_player/video_player.dart';
import 'package:geocoding/geocoding.dart';
import 'package:url_launcher/url_launcher.dart';

class VideoApp extends StatefulWidget {
  final String videoUrl;
  const VideoApp({Key? key, required this.videoUrl}) : super(key: key);

  @override
  _VideoAppState createState() => _VideoAppState();
}

class _VideoAppState extends State<VideoApp> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    _initializeVideoPlayerFuture = _controller.initialize();
    _controller.setLooping(true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      width: 120,
      child: Stack(
        children: [
          Container(
            child: FutureBuilder(
              future: _initializeVideoPlayerFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return AspectRatio(
                    aspectRatio: 3 / 4,
                    child: VideoPlayer(_controller),
                  );
                } else {
                  return const Center(child: CircularProgressIndicator());
                }
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 35, top: 55),
            child: Container(
              height: 40,
              child: IconButton(
                icon: Icon(
                  _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 32,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    _controller.value.isPlaying
                        ? _controller.pause()
                        : _controller.play();
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String friendName;
  final String friendId;

  const ChatScreen({Key? key, required this.friendId, required this.friendName})
    : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  TextEditingController _messageController = TextEditingController();

  String createChatId(String userId, String friendId) {
    return userId.compareTo(friendId) < 0
        ? "${userId}_$friendId"
        : "${friendId}_$userId";
  }

  void sendMessage(
    String msg,
    String type,
    int? duration,
    double? longitude,
    double? latitude, {
    String? address,
  }) async {
    if (msg.trim().isEmpty && type == "text") return;

    String chatId = createChatId(
      StaticData.model?.userId ?? '',
      widget.friendId,
    );
    String msgId = const Uuid().v4();

    MessageModel message = MessageModel(
      messageId: msgId,
      senderId: StaticData.model?.userId,
      receiverId: widget.friendId,
      text: msg,
      messageType: type,
      timestamp: DateTime.now(),
      duration: duration ?? 0,
      isRead: false,
      longitude: longitude,
      latitude: latitude,
      address: address,
    );

    await FirebaseFirestore.instance
        .collection("Rimshachats")
        .doc(chatId)
        .collection("messages")
        .doc(msgId)
        .set(message.toMap());

    await FirebaseFirestore.instance.collection("Rimshachats").doc(chatId).set({
      "participants": [StaticData.model?.userId, widget.friendId],
      "lastMessage":
          type == "location" ? "Location was sent" : _messageController.text,
      "updatedAt": FieldValue.serverTimestamp(),
    });

    _messageController.clear();
  }

  File? _photo;
  final ImagePicker _picker = ImagePicker();

  Future imgFromGallery() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _photo = File(pickedFile.path);
      uploadFile();
    }
  }

  Future uploadFile() async {
    if (_photo == null) return;
    final fileName = basename(_photo!.path);
    final destination = 'Rimshafiles/images/$fileName';
    final ref = FirebaseStorage.instance.ref(destination);
    await ref.putFile(_photo!);
    String url = await ref.getDownloadURL();
    sendMessage(url, "img", null, null, null);
  }

  File? _video;
  final ImagePicker _videopicker = ImagePicker();

  Future vidfromGallery() async {
    final pickedFile = await _videopicker.pickVideo(
      source: ImageSource.gallery,
    );

    setState(() {
      if (pickedFile != null) {
        _video = File(pickedFile.path);
        print(pickedFile.path);
        uploadVidFile();
      } else {
        print('No video selected.');
      }
    });
  }

  Future uploadVidFile() async {
    if (_video == null) return;
    final fileName = basename(_video!.path);
    final destination = 'Rimshafiles/videos/$fileName';

    try {
      final ref = FirebaseStorage.instance.ref(destination);

      await ref.putFile(_video!);
      String url = await ref.getDownloadURL();
      print(url);
      sendMessage(url, "video", null, null, null);

      setState(() {});
    } catch (e) {
      print('error occured');
    }
  }

  String? _pickedFilePath;

  Future<void> _uploadPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _pickedFilePath = result.files.single.path!;
      });

      final fileName = basename(_pickedFilePath!);
      final destination = 'Rimshafiles/pdf/$fileName';

      try {
        final ref = firebase_storage.FirebaseStorage.instance.ref(destination);

        await ref.putFile(File(_pickedFilePath!));

        final downloadUrl = await ref.getDownloadURL();

        sendMessage(downloadUrl, 'pdf', null, null, null);
      } catch (e) {
        print("Error uploading PDF: $e");
      }
    }
  }

  String recordFilePath = "";
  bool isRecording = false;
  final AudioController audioController = Get.put(AudioController());

  int _recordDuration = 0;
  Timer? _recordTimer;

  Future<bool> checkPermission() async {
    var micStatus = await Permission.microphone.status;
    if (!micStatus.isGranted) {
      micStatus = await Permission.microphone.request();
      if (!micStatus.isGranted) {
        return false;
      }
    }
    return true;
  }

  Future<String> getFilePath() async {
    String dir = (await getApplicationDocumentsDirectory()).path;
    String path = '$dir/${const Uuid().v4()}.mp3';
    return path;
  }

  void _startTimer() {
    _recordTimer?.cancel();
    setState(() {
      _recordDuration = 0;
    });
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _recordDuration++;
      });
    });
  }

  void _stopTimer() {
    _recordTimer?.cancel();
    _recordTimer = null;
  }

  void startRecord() async {
    bool hasPermission = await checkPermission();
    if (!hasPermission) return;

    recordFilePath = await getFilePath();

    RecordMp3.instance.start(recordFilePath, (type) {
      debugPrint("Record error: $type");
    });

    setState(() {
      isRecording = true;
      _recordDuration = 0;
    });

    _startTimer();
    audioController.start.value = DateTime.now();
  }

  void stopRecord() async {
    bool result = await RecordMp3.instance.stop();
    _stopTimer();

    if (result) {
      setState(() {
        isRecording = false;
      });
      audioController.end.value = DateTime.now();
      audioController.calcDurationInSeconds();
      var ap = AudioPlayer();
      await ap.play(AssetSource("audio/Notification.mp3"));
      ap.onPlayerComplete.listen((a) {});
      uploadAudio(File(recordFilePath));
    } else {
      setState(() {
        isRecording = false;
      });
      debugPrint("Failed to stop recording");
    }
  }

  @override
  Future<void> uploadAudio(File file) async {
    try {
      audioController.isUploading.value = true;
      String fileName = const Uuid().v4();
      Reference ref = FirebaseStorage.instance.ref().child(
        "Rimshafiles/audios/$fileName.mp3",
      );
      UploadTask uploadTask = ref.putFile(file);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      sendMessage(downloadUrl, "audio", _recordDuration, null, null);

      audioController.isUploading.value = false;
    } catch (e) {
      audioController.isUploading.value = false;
      debugPrint("Audio upload error: $e");
    }
  }

  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('Location services are disabled.');
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Future<void> sendLocation() async {
    try {
      Position pos = await _getCurrentLocation();

      List<Placemark> placemarks = await placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      );
      String address =
          placemarks.isNotEmpty
              ? "${placemarks.first.name}, ${placemarks.first.locality}, ${placemarks.first.administrativeArea}, ${placemarks.first.country}"
              : "Unknown location";

      sendMessage(
        " location is sent",
        'location',
        null,
        pos.longitude,
        pos.latitude,
        address: address,
      );
      print('Location sent: $address');
    } catch (e) {
      debugPrint("Error sending location: $e");
    }
  }

  Future<void> openMap(double latitude, double longitude) async {
    final Uri googleMapsUrl = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$latitude,$longitude",
    );

    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.inAppWebView);
    } else {
      throw "Could not open Google Maps.";
    }
  }

  @override
  Widget build(BuildContext context) {
    String chatId = createChatId(
      StaticData.model?.userId ?? '',
      widget.friendId,
    );
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.only(top: 30),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
                SizedBox(
                  width: 200,
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () {
                          sendLocation();
                        },
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.teal,
                          child: Text(
                            widget.friendName[0].toUpperCase(),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.friendName,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            "Active now",
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.call_outlined, color: Colors.black, size: 25),
                SizedBox(width: 20),
                Icon(Icons.videocam_outlined, color: Colors.black, size: 28),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection("Rimshachats")
                      .doc(chatId)
                      .collection("messages")
                      .orderBy("timestamp", descending: true)
                      .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }
                var docs = snapshot.data!.docs;
                return ListView.builder(
                  reverse: true,
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    MessageModel msg = MessageModel.fromMap(
                      docs[index].data() as Map<String, dynamic>,
                    );
                    bool isMe = msg.senderId == StaticData.model?.userId;
                    final pdfName =
                        msg.text != null
                            ? basename(Uri.decodeFull(msg.text!))
                            : "";

                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: EdgeInsets.all(6),
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.blueAccent : Colors.teal[300],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child:
                            msg.messageType == "location"
                                ? GestureDetector(
                                  onTap:
                                      () => openMap(
                                        msg.latitude ?? 0,
                                        msg.longitude ?? 0,
                                      ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        height: 150,
                                        width: 250,
                                        child: GoogleMap(
                                          initialCameraPosition: CameraPosition(
                                            target: LatLng(
                                              msg.latitude ?? 0,
                                              msg.longitude ?? 0,
                                            ),
                                            zoom: 15,
                                          ),
                                          markers: {
                                            Marker(
                                              markerId: MarkerId(
                                                msg.messageId ?? "loc",
                                              ),
                                              position: LatLng(
                                                msg.latitude ?? 0,
                                                msg.longitude ?? 0,
                                              ),
                                              infoWindow: InfoWindow(
                                                title: msg.address,
                                              ),
                                            ),
                                          },
                                          zoomControlsEnabled: false,
                                          liteModeEnabled: true,
                                          myLocationButtonEnabled: false,
                                        ),
                                      ),
                                      SizedBox(height: 6),
                                      Text(
                                        msg.address ?? "Current Location",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                                : msg.messageType == "img"
                                ? Image.network(msg.text ?? "", height: 120)
                                : msg.messageType == "video"
                                ? VideoApp(videoUrl: msg.text!)
                                : msg.messageType == "pdf"
                                ? Column(
                                  children: [
                                    Text(
                                      "PDF: $pdfName",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    ElevatedButton.icon(
                                      icon: Icon(Icons.picture_as_pdf),
                                      label: Text("Open PDF "),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (_) => PdfViewerScreen(
                                                  pdfUrl: msg.text!,
                                                  pdfName: pdfName,
                                                ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                )
                                : msg.messageType == "audio"
                                ? AudioMessageBubble(
                                  audioUrl: msg.text!,
                                  id: msg.messageId!,
                                  duration: msg.duration,
                                )
                                : Text(
                                  msg.text ?? "",
                                  style: TextStyle(color: Colors.white),
                                ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  icon: Icon(Icons.attach_file, color: Colors.black),
                  onPressed: () {
                    vidfromGallery();
                  },
                ),
                Container(
                  width: 195,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 10),
                      isRecording
                          ? Expanded(
                            child: Container(
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.red.shade100,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Center(
                                child: Text(
                                  "Recording... ${_recordDuration.toString()}",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          )
                          : Expanded(
                            child: Center(
                              child: TextField(
                                controller: _messageController,
                                textInputAction: TextInputAction.send,
                                onSubmitted: (value) {
                                  if (value.isNotEmpty) {
                                    sendMessage(
                                      _messageController.text,
                                      "text",
                                      null,
                                      null,
                                      null,
                                    );
                                  }
                                },
                                decoration: InputDecoration(
                                  hintText: "Type a message",
                                  border: InputBorder.none,
                                  hintStyle: TextStyle(fontSize: 13),
                                  contentPadding: EdgeInsets.only(bottom: 12),
                                ),
                              ),
                            ),
                          ),
                      InkWell(
                        onTap: () {
                          _uploadPdf();
                        },
                        child: Icon(
                          Icons.sticky_note_2_outlined,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(width: 10),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.camera_alt_outlined, color: Colors.black),
                  onPressed: () {
                    imgFromGallery();
                  },
                ),
                IconButton(
                  icon: Icon(
                    isRecording ? Icons.stop : Icons.mic_outlined,
                    color: isRecording ? Colors.red : Colors.black,
                  ),
                  onPressed: () {
                    if (isRecording) {
                      stopRecord();
                    } else {
                      startRecord();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
