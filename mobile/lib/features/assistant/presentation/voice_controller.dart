import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/voice_capture.dart';

/// Short microphone recording; errors are shown in the chat instead of
/// escaping into Flutter's unhandled asynchronous exception overlay.
class VoiceController extends ChangeNotifier {
  VoiceController({
    required this.capture,
    required this.transcribe,
    this.rationaleSeen = false,
    this.autoStart = false,
    this.onRationaleAccepted,
  });

  final VoiceCapture capture;
  final Future<String> Function(VoiceClip clip) transcribe;
  final VoidCallback? onRationaleAccepted;

  bool rationaleSeen;
  final bool autoStart;
  bool showingRationale = false;
  bool denied = false;
  bool recording = false;
  bool processing = false;
  Duration elapsed = Duration.zero;
  String? transcript;
  String? error;
  Timer? _timer;
  bool _busy = false;
  bool _disposed = false;

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  Future<void> tap() async {
    if (_disposed || _busy || processing) return;
    if (recording) {
      await _finish();
      return;
    }
    if (!rationaleSeen) {
      showingRationale = true;
      _emit();
      return;
    }
    _busy = true;
    try {
      final allowed = await capture.ensurePermission();
      if (_disposed) return;
      if (!allowed) {
        denied = true;
        recording = false;
        _emit();
        return;
      }
      await capture.start();
      if (_disposed) {
        await capture.cancel();
        return;
      }
      transcript = null;
      error = null;
      denied = false;
      recording = true;
      elapsed = Duration.zero;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        elapsed += const Duration(seconds: 1);
        if (elapsed.inSeconds >= 60) {
          unawaited(_finish());
          return;
        }
        _emit();
      });
      _emit();
    } on Object {
      recording = false;
      error = 'voice_failed';
      _emit();
    } finally {
      _busy = false;
    }
  }

  Future<void> acceptRationale() async {
    rationaleSeen = true;
    showingRationale = false;
    _emit();
    onRationaleAccepted?.call();
    await tap();
  }

  void dismissRationale() {
    showingRationale = false;
    _emit();
  }

  Future<void> cancel() async {
    if (processing) return;
    _timer?.cancel();
    recording = false;
    elapsed = Duration.zero;
    try {
      await capture.cancel();
    } on Object {
      error = 'voice_failed';
    } finally {
      _emit();
    }
  }

  Future<void> _finish() async {
    if (!recording || processing) return;
    _timer?.cancel();
    recording = false;
    processing = true;
    _emit();
    VoiceClip? clip;
    try {
      clip = await capture.stop();
      if (_disposed) return;
      if (clip == null) {
        error = 'voice_empty';
        return;
      }
      final text = await transcribe(clip);
      if (text.trim().isNotEmpty) {
        transcript = text.trim();
      } else {
        error = 'voice_empty';
      }
    } on Object {
      error = 'voice_failed';
    } finally {
      if (clip != null) {
        deleteVoiceFile(clip.path);
      }
      processing = false;
      _emit();
    }
  }

  Future<void> _release() async {
    try {
      if (recording) await capture.cancel();
    } on Object {
      // The capture device may have disconnected during navigation.
    } finally {
      final mic = capture;
      if (mic is ManagedVoiceCapture) {
        try {
          await mic.dispose();
        } on Object {
          // No active screen to report a platform disposal error to.
        }
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    unawaited(_release());
    super.dispose();
  }
}
