import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'voice_capture.dart';

/// Android records an M4A file. Browsers return an in-memory blob URL.
class RecordVoiceCapture implements ManagedVoiceCapture {
  RecordVoiceCapture({AudioRecorder? recorder})
    : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;
  DateTime? _started;

  @override
  Future<bool> ensurePermission() => _recorder.hasPermission();

  @override
  Future<void> start() async {
    var encoder = AudioEncoder.aacLc;
    var path = '';
    if (kIsWeb) {
      if (await _recorder.isEncoderSupported(AudioEncoder.opus)) {
        encoder = AudioEncoder.opus;
      } else if (!await _recorder.isEncoderSupported(encoder)) {
        throw UnsupportedError('No supported recording format');
      }
    } else {
      final dir = await getTemporaryDirectory();
      path = p.join(
        dir.path,
        'ng-voice-${DateTime.now().microsecondsSinceEpoch}.m4a',
      );
    }
    await _recorder.start(
      RecordConfig(
        encoder: encoder,
        bitRate: 64000,
        sampleRate: 22050,
        numChannels: 1,
      ),
      path: path,
    );
    _started = DateTime.now();
  }

  @override
  Future<VoiceClip?> stop() async {
    final path = await _recorder.stop();
    if (path == null) return null;
    final elapsed = DateTime.now().difference(_started ?? DateTime.now());
    final seconds = elapsed.inSeconds.clamp(1, 60);
    return VoiceClip(path, seconds);
  }

  @override
  Future<void> cancel() => _recorder.cancel();

  @override
  Future<void> dispose() => _recorder.dispose();
}
