import 'dart:io';
import 'dart:typed_data';

Future<({Uint8List bytes, String mimeType})> readVoiceFile(String path) async =>
    (bytes: await File(path).readAsBytes(), mimeType: 'audio/mp4');

void deleteVoiceFile(String path) {
  try {
    File(path).deleteSync();
  } on FileSystemException {
    // The temporary file may already have been removed by the OS.
  }
}
