import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:permission_handler/permission_handler.dart';

typedef void StreamStateCallback(MediaStream stream);

class Signaling {
  /// ICE Server configuration (Google STUN)
  final Map<String, dynamic> _configuration = {
    'iceServers': [
      {
        'urls': [
          'stun:stun1.l.google.com:19302',
          'stun:stun2.l.google.com:19302',
        ],
      },
    ],
  };

  RTCPeerConnection? peerConnection;
  MediaStream? localStream;
  MediaStream? remoteStream;
  String? roomId;
  String? currentRoomText;
  StreamStateCallback? onAddRemoteStream;

  /// Ask for camera/mic permissions
  Future<void> _requestPermissions({bool video = true}) async {
    final permissions = [Permission.microphone];
    if (video) permissions.add(Permission.camera);
    await permissions.request();
  }

  /// Open camera/mic & attach to renderers
  Future<void> openUserMedia(
    RTCVideoRenderer localVideo,
    RTCVideoRenderer remoteVideo, {
    bool video = true,
  }) async {
    await _requestPermissions(video: video);

    final constraints = {
      'audio': true,
      'video': video ? {'facingMode': 'user'} : false,
    };

    final stream = await navigator.mediaDevices.getUserMedia(constraints);

    localVideo.srcObject = stream;
    localStream = stream;

    remoteStream = await createLocalMediaStream('key');
    remoteVideo.srcObject = remoteStream;

    print('✅ Local media stream initialized '
        '(audio: true, video: $video, tracks: ${localStream?.getTracks().length})');
  }

  /// Create a new call room (caller side)
  Future<String> createRoom(
    RTCVideoRenderer remoteRenderer, {
    required String callerId,
    required String callerName,
    required String receiverId,
    required String receiverName,
    required bool isVideo,
  }) async {
    if (localStream == null) {
      throw Exception('❌ localStream is null. Call openUserMedia() before createRoom()');
    }

    final db = FirebaseFirestore.instance;
    final callDoc = db.collection('RimshaCalls').doc();
   

    peerConnection = await createPeerConnection(_configuration);
    _registerPeerConnectionListeners();

    // Add local tracks
    localStream!.getTracks().forEach((track) {
      peerConnection?.addTrack(track, localStream!);
    });

    // Candidate subcollections
    final callerCandidates = callDoc.collection('callerCandidates');
    final calleeCandidates = callDoc.collection('calleeCandidates');

    peerConnection?.onIceCandidate = (RTCIceCandidate? candidate) async {
      if (candidate == null) return;
      try {
       await callerCandidates.add(candidate.toMap());
      } catch (e) {
        print('❌ Error adding ICE candidate (caller): $e');
      }
    };
RTCSessionDescription offer = await peerConnection!.createOffer();
    await peerConnection!.setLocalDescription(offer);
    print('Created offer: $offer');
     Map<String, dynamic> roomWithOffer = {'offer': offer.toMap()};
      await callDoc.set(roomWithOffer);
    var roomId = callDoc.id;
      print('New room created with SDK offer. Room ID: $roomId');
    currentRoomText = 'Current room is $roomId - You are the caller!';
    peerConnection?.onTrack = (RTCTrackEvent event) async {
      print('🎥 onTrack triggered, streams: ${event.streams[0]}');
      try {
       
      event.streams[0].getTracks().forEach((track) {
        print('Add a track to the remoteStream $track');
        remoteStream?.addTrack(track);
      });
        
      } catch (e) {
        print('❌ onTrack error: $e');
      }
    };

   

    // Create Firestore doc
    await callDoc.set({
      'roomId': roomId,
      'callerId': callerId,
      'callerName': callerName,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'isVideo': isVideo,
      'callStatus': 'ringing',
      'isAccepted': false,
      'isEnded': false,
      'offer': {'type': offer.type, 'sdp': offer.sdp},
      'timestamp': FieldValue.serverTimestamp(),
    });

    print('📞 Room created: $roomId');
    

    // Listen for answer from receiver
    callDoc.snapshots().listen((snapshot) async {
       Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
      if (data == null) return;

      if (data['answer'] != null &&
          peerConnection?.getRemoteDescription() == null) {
        final answer = RTCSessionDescription(
          data['answer']['sdp'],
          data['answer']['type'],
        );
        try {
          await peerConnection?.setRemoteDescription(answer);
          print('✅ Remote description set (answer)');
        } catch (e) {
          print('❌ Error setting remote description: $e');
        }
      }
    });

    // Listen for callee ICE candidates
    calleeCandidates.snapshots().listen((snapshot) async {
     snapshot.docChanges.forEach((change) {
        if (change.type == DocumentChangeType.added) {
          Map<String, dynamic> data = change.doc.data() as Map<String, dynamic>;
          print('Got new remote ICE candidate: ${jsonEncode(data)}');
          peerConnection!.addCandidate(
            RTCIceCandidate(
              data['candidate'],
              data['sdpMid'],
              data['sdpMLineIndex'],
            ),
          );
        }
      });
    });

    return roomId;
  }

  /// Join an existing call room (callee side)
  Future<void> joinRoom(
    String roomIdParam,
    RTCVideoRenderer remoteRenderer,
  ) async {
   

    final db = FirebaseFirestore.instance;
    final roomRef = db.collection('RimshaCalls').doc(roomIdParam);
    final roomSnapshot = await roomRef.get();
print('Got room ${roomSnapshot.exists}');


    peerConnection = await createPeerConnection(_configuration);
    _registerPeerConnectionListeners();

    // Add local stream
    localStream!.getTracks().forEach((track) {
      peerConnection?.addTrack(track, localStream!);
    });

    final calleeCandidates = roomRef.collection('calleeCandidates');

    peerConnection?.onIceCandidate = (RTCIceCandidate? candidate) async {
      if (candidate == null){ print('onIceCandidate: complete!'); return;}
      try {
        print('onIceCandidate: ${candidate.toMap()}');
       await calleeCandidates.add(candidate.toMap());
      } catch (e) {
        print('❌ Error adding callee ICE candidate: $e');
      }
    };

    peerConnection?.onTrack = (RTCTrackEvent event) async {
      print('🎥 Callee onTrack triggered, streams: ${event.streams.length}');
      try {
         print('Got remote track: ${event.streams[0]}');
        event.streams[0].getTracks().forEach((track) {
          print('Add a track to the remoteStream: $track');
          remoteStream?.addTrack(track);
        });
      } catch (e) {
        print('❌ Callee onTrack error: $e');
      }
    };

    // Set offer from Firestore
   var data = roomSnapshot.data() as Map<String, dynamic>;
      print('Got offer $data');
      var offer = data['offer'];
      await peerConnection?.setRemoteDescription(
        RTCSessionDescription(offer['sdp'], offer['type']),
      );
      var answer = await peerConnection!.createAnswer();
      print('Created Answer $answer');

      await peerConnection!.setLocalDescription(answer);

      Map<String, dynamic> roomWithAnswer = {
        'answer': {'type': answer.type, 'sdp': answer.sdp}
      };

    await roomRef.update(roomWithAnswer);
    
     roomRef.collection('callerCandidates').snapshots().listen((snapshot) {
        snapshot.docChanges.forEach((document) {
          var data = document.doc.data() as Map<String, dynamic>;
          print(data);
          print('Got new remote ICE candidate: $data');
          peerConnection!.addCandidate(
            RTCIceCandidate(
              data['candidate'],
              data['sdpMid'],
              data['sdpMLineIndex'],
            ),
          );
        });
      });
 
    print('✅ Joined room $roomIdParam');
  }

  /// End call & cleanup
Future<void> hangUp(RTCVideoRenderer localVideo) async {
  try {
    // 🛑 Stop all local media tracks
    if (localVideo.srcObject != null) {
      for (var track in localVideo.srcObject!.getTracks()) {
        track.stop();
      }
    }

    // 🛑 Stop all remote tracks
    if (remoteStream != null) {
      for (var track in remoteStream!.getTracks()) {
        track.stop();
      }
    }

    // 🧹 Close peer connection
    if (peerConnection != null) {
      await peerConnection!.close();
      peerConnection = null;
      print('✅ Peer connection closed');
    }

    // 🧹 Dispose streams
    await localStream?.dispose();
    await remoteStream?.dispose();
    localStream = null;
    remoteStream = null;

    // 🔥 Update call status & cleanup Firestore data
    if (roomId != null) {
      final db = FirebaseFirestore.instance;

      try {
        // Update call status fields (for RimshaCalls)
        await db.collection('RimshaCalls').doc(roomId).update({
          'callStatus': 'ended',
          'isEnded': true,
        });
        print('📴 Call ended (room: $roomId)');
      } catch (e) {
        print('❌ Firestore call status update error: $e');
      }

      // Optional: If you also have a "rooms" collection — clean it up safely
    
    }
  } catch (e) {
    print('❌ Hangup error: $e');
  }
}


  /// Register state listeners
  void _registerPeerConnectionListeners() {
     peerConnection?.onIceGatheringState = (RTCIceGatheringState state) {
      print('ICE gathering state changed: $state');
    };

 peerConnection?.onConnectionState = (RTCPeerConnectionState state) {
      print('Connection state change: $state');
    };

    peerConnection?.onSignalingState = (RTCSignalingState state) {
      print('Signaling state change: $state');
    };

    peerConnection?.onIceGatheringState = (RTCIceGatheringState state) {
      print('ICE connection state change: $state');
    };

    peerConnection?.onAddStream = (MediaStream stream) {
      print("Add remote stream");
      onAddRemoteStream?.call(stream);
      remoteStream = stream;
    };
  }

  /// Listen for incoming calls
  Stream<QuerySnapshot<Map<String, dynamic>>> incomingCalls(String userId) {
    return FirebaseFirestore.instance
        .collection('RimshaCalls')
        .where('receiverId', isEqualTo: userId)
        .where('callStatus', isEqualTo: 'ringing')
        .where('isEnded', isEqualTo: false)
        .snapshots();
  }
}
