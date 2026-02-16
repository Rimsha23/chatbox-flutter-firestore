import 'package:flutter/material.dart';
import 'package:flutter_firebase_practice/signaling.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

class VideoCallScreen extends StatefulWidget {
  final String callerId;
  final String callerName;
  final String receiverId;
  final String receiverName;
  final String? roomId;
  final bool isCaller;

  const VideoCallScreen({
    super.key,
    required this.callerId,
    required this.callerName,
    required this.receiverId,
    required this.receiverName,
    this.roomId,
    required this.isCaller,
  });

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  final Signaling signaling = Signaling();

  final RTCVideoRenderer localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer remoteRenderer = RTCVideoRenderer();

  String? _roomId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _setupCall();
  }

  Future<void> _setupCall() async {
    try {
      
      await localRenderer.initialize();
      await remoteRenderer.initialize();

      
      signaling.onAddRemoteStream = (stream) {
        if (mounted && stream != null) {
          remoteRenderer.srcObject = stream;
          setState(() {});
        }
      };

      
      await signaling.openUserMedia(localRenderer, remoteRenderer, video: true);

     
      if (widget.isCaller) {
        _roomId = await signaling.createRoom(
          remoteRenderer,
          callerId: widget.callerId,
          callerName: widget.callerName,
          receiverId: widget.receiverId,
          receiverName: widget.receiverName,
          isVideo: true,
        );
      } else {
        _roomId = widget.roomId;
        if (_roomId != null) {
          await signaling.joinRoom(_roomId!, remoteRenderer);
        }
      }

      setState(() => _loading = false);
    } catch (e) {
      debugPrint('❌ Error setting up video call: $e');
    }
  }

  Future<void> _hangupAndClose() async {
    try {
      await signaling.hangUp(localRenderer);
      await Future.delayed(const Duration(milliseconds: 200));
    } catch (e) {
      debugPrint('❌ Hangup error: $e');
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    try {
    
      localRenderer.srcObject?.getTracks().forEach((t) => t.stop());
      remoteRenderer.srcObject?.getTracks().forEach((t) => t.stop());
      localRenderer.srcObject = null;
      remoteRenderer.srcObject = null;

      localRenderer.dispose();
      remoteRenderer.dispose();
    } catch (e) {
      debugPrint('Renderer dispose error: $e');
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          widget.isCaller
              ? 'Calling ${widget.receiverName}'
              : 'Connecting to ${widget.callerName}',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : Stack(
              children: [
               
                Positioned.fill(
                  child: RTCVideoView(
                    remoteRenderer,
                    mirror: false,
                    objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                  ),
                ),

               
                Positioned(
                  right: 16,
                  top: 16,
                  width: 120,
                  height: 160,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: RTCVideoView(
                      localRenderer,
                      mirror: true,
                      objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                    ),
                  ),
                ),

                
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: FloatingActionButton(
                      backgroundColor: Colors.red,
                      onPressed: _hangupAndClose,
                      child: const Icon(Icons.call_end, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
