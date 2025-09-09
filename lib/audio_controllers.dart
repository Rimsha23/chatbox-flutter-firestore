import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class AudioController extends GetxController {
  final _isRecordPlaying = false.obs;
  final isRecording = false.obs;
  final isSending = false.obs;
  final isUploading = false.obs;

  final _currentId = ''.obs;
  final start = DateTime.now().obs;
  final end = DateTime.now().obs;

  var completedPercentage = 0.0.obs;
  var currentDuration = 0.obs;
  var totalDuration = 0.obs;

  bool get isRecordPlaying => _isRecordPlaying.value;
  bool get isRecordingValue => isRecording.value;
  String get currentId => _currentId.value;

  late final AudioPlayerService _audioPlayerService;

  @override
  void onInit() {
    _audioPlayerService = AudioPlayerAdapter();

    _audioPlayerService.getAudioPlayer.onDurationChanged.listen((duration) {
      totalDuration.value = duration.inMicroseconds;
    });

    _audioPlayerService.getAudioPlayer.onPositionChanged.listen((duration) {
      currentDuration.value = duration.inMicroseconds;
      if (totalDuration.value > 0) {
        completedPercentage.value =
            currentDuration.value.toDouble() / totalDuration.value.toDouble();
      }
    });

    _audioPlayerService.getAudioPlayer.onPlayerComplete.listen((event) async {
      await _audioPlayerService.stop();
      _isRecordPlaying.value = false;
    });

    super.onInit();
  }

  @override
  void onClose() {
    super.onClose();
  }

  Future<void> onPressedPlayButton(String id, String url) async {
    if (_currentId.value == id && isRecordPlaying) {
      await _pauseRecord();
      return;
    }

    if (_currentId.value != id && isRecordPlaying) {
      await _audioPlayerService.getAudioPlayer.stop();
    }

    _currentId.value = id;

    try {
      await _audioPlayerService.play(url);
      _isRecordPlaying.value = true;
    } catch (e) {
      print("Audio play failed: $e");
      _isRecordPlaying.value = false;
    }
  }

  int calcDurationInSeconds() {
    var seconds = end.value.difference(start.value).inSeconds;
    return seconds;
  }

  Future<void> _pauseRecord() async {
    _isRecordPlaying.value = false;
    await _audioPlayerService.pause();
  }
}

abstract class AudioPlayerService {
  void dispose();
  Future<void> play(String url);
  Future<void> resume();
  Future<void> pause();
  Future<void> release();
  Future<void> stop();

  AudioPlayer get getAudioPlayer;
}

class AudioPlayerAdapter implements AudioPlayerService {
  late AudioPlayer _audioPlayer;

  @override
  AudioPlayer get getAudioPlayer => _audioPlayer;

  AudioPlayerAdapter() {
    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() async {
    await _audioPlayer.dispose();
  }

  @override
  Future<void> pause() async {
    await _audioPlayer.pause();
  }

  @override
  @override
  Future<void> play(String url) async {
    await _audioPlayer.play(UrlSource(url));
    await _audioPlayer.setVolume(1.0);
  }

  @override
  Future<void> release() async {
    await _audioPlayer.release();
  }

  @override
  Future<void> resume() async {
    await _audioPlayer.resume();
  }

  @override
  Future<void> stop() async {
    await _audioPlayer.stop();
  }
}

class AudioDuration {
  static double calculate(Duration soundDuration) {
    if (soundDuration.inSeconds > 60) {
      return 70.w;
    } else if (soundDuration.inSeconds > 50) {
      return 65.w;
    } else if (soundDuration.inSeconds > 40) {
      return 60.w;
    } else if (soundDuration.inSeconds > 30) {
      return 55.w;
    } else if (soundDuration.inSeconds > 20) {
      return 50.w;
    } else if (soundDuration.inSeconds > 10) {
      return 45.w;
    } else {
      return 40.w;
    }
  }
}
