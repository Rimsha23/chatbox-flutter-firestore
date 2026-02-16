import 'package:flutter/material.dart';
import 'package:flutter_firebase_practice/signaling.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

class AudioCallScreen extends StatefulWidget {
  final String callerId;
  final String callerName;  
  final String receiverId;
  final String receiverName;
  final String? roomId;
  final bool isCaller;

  const AudioCallScreen({
    super.key,
    required this.callerId,
    required this.callerName,
    required this.receiverId,
    required this.receiverName,
    this.roomId,
    required this.isCaller,
  });

  @override
  State<AudioCallScreen> createState() => _AudioCallScreenState();
}

class _AudioCallScreenState extends State<AudioCallScreen> {
  final Signaling signaling = Signaling();
  final RTCVideoRenderer localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer remoteRenderer = RTCVideoRenderer();

  String? _roomId;
  bool _loading = true;
  bool _connected = false;

  @override
  void initState() {
    super.initState();
    _setupAudioCall();
  }

  Future<void> _setupAudioCall() async {
    try {
     
      await remoteRenderer.initialize().whenComplete(()async {
             signaling.onAddRemoteStream = (stream) {
        if (mounted && stream != null) {
          remoteRenderer.srcObject = stream;
          setState(() => _connected = true);
        }
      };

      
      await signaling.openUserMedia(localRenderer, remoteRenderer, video: false);

      
      if (widget.isCaller) {
        _roomId = await signaling.createRoom(
          remoteRenderer,
          callerId: widget.callerId,
          callerName: widget.callerName,
          receiverId: widget.receiverId,
          receiverName: widget.receiverName,
          isVideo: false,
        );
      } else {
        _roomId = widget.roomId;
        if (_roomId != null) {
          await signaling.joinRoom(_roomId!, remoteRenderer);
        }
      }

      setState(() => _loading = false);
      },);

 
    } catch (e) {
      debugPrint('❌ Error setting up audio call: $e');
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
      // ✅ Stop all media tracks before disposing
      localRenderer.srcObject?.getTracks().forEach((t) => t.stop());
      remoteRenderer.srcObject?.getTracks().forEach((t) => t.stop());
      localRenderer.srcObject = null;
      remoteRenderer.srcObject = null;
debugPrint('Renderer disposed');
      localRenderer.dispose();
      remoteRenderer.dispose();
    } catch (e) {
      debugPrint('Renderer dispose error: $e');
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isCaller
        ? 'Calling ${widget.receiverName}...'
        : 'Connecting to ${widget.callerName}...';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          _connected ? 'In Call' : title,
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _connected ? Icons.call : Icons.phone_in_talk,
                  size: 100,
                  color: _connected ? Colors.green : Colors.white54,
                ),
                const SizedBox(height: 30),
                Text(
                  widget.isCaller
                      ? 'Calling ${widget.receiverName}'
                      : 'Incoming call from ${widget.callerName}',
                  style: const TextStyle(color: Colors.white, fontSize: 20),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 50),
                FloatingActionButton(
                  backgroundColor: Colors.red,
                  onPressed: _hangupAndClose,
                  child: const Icon(Icons.call_end, color: Colors.white),
                ),
              ],
            ),
    );
  }
}
