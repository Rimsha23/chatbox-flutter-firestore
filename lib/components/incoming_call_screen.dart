import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_firebase_practice/components/audio_call_screen.dart';
import 'package:flutter_firebase_practice/components/video_call_screen.dart';
import 'package:flutter_firebase_practice/static_data.dart';

class IncomingCallScreen extends StatelessWidget {
  final String callerName;
  final String roomId;
  final bool isVideo;

  const IncomingCallScreen({
    Key? key,
    required this.callerName,
    required this.roomId,
    required this.isVideo,
  }) : super(key: key);

  Future<void> _acceptCall(BuildContext context) async {
    
    await FirebaseFirestore.instance.collection('RimshaCalls').doc(roomId).update({
      'callStatus': 'accepted',
      'isAccepted': true,
    });

    
    final doc = await FirebaseFirestore.instance.collection('RimshaCalls').doc(roomId).get();
    final data = doc.data()!;
    final callerId = data['callerId'] as String?;
    final callerNameVal = data['callerName'] as String?;
    final receiverId = data['receiverId'] as String?;
    final receiverName = data['receiverName'] as String?;

    if (isVideo) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => VideoCallScreen(
            roomId: roomId,
            isCaller: false,
            callerName: callerNameVal ?? callerName,
            receiverName: receiverName ?? StaticData.model!.name,
            callerId: callerId ?? '',
            receiverId: receiverId ?? StaticData.model!.userId!,
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AudioCallScreen(
            roomId: roomId,
            isCaller: false,
            callerName: callerNameVal ?? callerName,
            receiverName: receiverName ?? StaticData.model!.name,
            callerId: callerId ?? '',
            receiverId: receiverId ?? StaticData.model!.userId!,
          ),
        ),
      );
    }
  }

  Future<void> _rejectCall(BuildContext context) async {
    await FirebaseFirestore.instance.collection('RimshaCalls').doc(roomId).update({
      'callStatus': 'ended',
      'isEnded': true,
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("📞 Incoming ${isVideo ? 'Video' : 'Audio'} Call",
                style: const TextStyle(color: Colors.white, fontSize: 22)),
            const SizedBox(height: 16),
            Text(callerName,
                style: const TextStyle(color: Colors.white, fontSize: 28)),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FloatingActionButton(
                  backgroundColor: Colors.red,
                  heroTag: "reject",
                  onPressed: () => _rejectCall(context),
                  child: const Icon(Icons.call_end),
                ),
                const SizedBox(width: 40),
                FloatingActionButton(
                  backgroundColor: Colors.green,
                  heroTag: "accept",
                  onPressed: () => _acceptCall(context),
                  child: const Icon(Icons.call),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
