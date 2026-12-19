export 'voice_file_io.dart' if (dart.library.js_interop) 'voice_file_web.dart';

/// A short recording the chat uploads and then deletes.
class VoiceClip {
  const VoiceClip(this.path, this.seconds);

  final String path;
  final int seconds;
}

/// The microphone. Widget tests supply a fake; the screen uses [RecordVoiceCapture].
abstract class VoiceCapture {
  Future<bool> ensurePermission();

  Future<void> start();

  Future<VoiceClip?> stop();

  Future<void> cancel();
}

/// A microphone that owns platform resources for the lifetime of the chat.
abstract interface class ManagedVoiceCapture implements VoiceCapture {
  Future<void> dispose();
}
