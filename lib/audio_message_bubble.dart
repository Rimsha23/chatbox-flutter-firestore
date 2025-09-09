import 'package:flutter/material.dart';
import 'package:flutter_firebase_practice/audio_controllers.dart';
import 'package:get/get.dart';

class AudioMessageBubble extends StatelessWidget {
  final String audioUrl;
  final int? duration;
  final String id;

  AudioMessageBubble({
    Key? key,
    required this.audioUrl,
    required this.id,
    this.duration,
  }) : super(key: key);

  final AudioController _controller = Get.put(AudioController());

  String _formatDuration(int seconds) {
    final d = Duration(seconds: seconds);
    return d.toString().split('.').first.padLeft(4, "0");
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      width: 250,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Obx(() {
            bool isPlaying =
                _controller.isRecordPlaying && _controller.currentId == id;
            return IconButton(
              icon: Icon(
                isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                color: Colors.white,
                size: 30,
              ),
              onPressed: () {
                print(audioUrl);
                _controller.onPressedPlayButton(id, audioUrl);
              },
            );
          }),

          SizedBox(width: 8),

          Expanded(
            child: Obx(() {
              return LinearProgressIndicator(
                value:
                    _controller.currentId == id
                        ? _controller.completedPercentage.value
                        : 0.0,
                backgroundColor: Colors.white24,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                minHeight: 4,
              );
            }),
          ),

          SizedBox(width: 8),

          Obx(() {
            String current =
                _controller.currentId == id
                    ? _formatDuration(
                      (_controller.currentDuration.value ~/ 1000000),
                    )
                    : "00:00";
            String total = _formatDuration(duration ?? 0);

            return Text(
              "$current / $total",
              style: TextStyle(color: Colors.white, fontSize: 12),
            );
          }),
        ],
      ),
    );
  }
}
