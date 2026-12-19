import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// The recorder's blob is local to this browser. Never fetch an external URL.
Future<({Uint8List bytes, String mimeType})> readVoiceFile(String path) async {
  if (!path.startsWith('blob:')) {
    throw const FormatException('Invalid recording URL');
  }
  final response = await web.window.fetch(path.toJS).toDart;
  if (!response.ok) throw const FormatException('Recording unavailable');
  final blob = await response.blob().toDart;
  final mimeType = blob.type.split(';').first.trim().toLowerCase();
  if (blob.size == 0 ||
      blob.size > 1000000 ||
      (mimeType != 'audio/webm' && mimeType != 'audio/mp4')) {
    throw const FormatException('Invalid recording');
  }
  final buffer = await blob.arrayBuffer().toDart;
  return (bytes: buffer.toDart.asUint8List(), mimeType: mimeType);
}

void deleteVoiceFile(String path) {
  if (path.startsWith('blob:')) web.URL.revokeObjectURL(path);
}
