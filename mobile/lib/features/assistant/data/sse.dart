import 'dart:convert';

/// One server-sent event from the assistant stream.
class SseEvent {
  const SseEvent(this.name, this.data);

  final String name;
  final String data;
}

/// Parses a complete SSE payload. Events are separated by a blank line.
List<SseEvent> parseSse(String payload) {
  final events = <SseEvent>[];
  for (final block in payload.split('\n\n')) {
    var name = 'message';
    final data = StringBuffer();
    for (final line in block.split('\n')) {
      if (line.startsWith('event:')) {
        name = line.substring(6).trim();
      } else if (line.startsWith('data:')) {
        if (data.isNotEmpty) data.write('\n');
        data.write(line.substring(5).trim());
      }
    }
    if (block.trim().isNotEmpty) events.add(SseEvent(name, data.toString()));
  }
  return events;
}

/// Parse frames across arbitrary network boundaries (including CRLF).
/// Ignore comments/heartbeats and never publish an unterminated frame.
Stream<SseEvent> parseSseStream(Stream<String> chunks) async* {
  var name = 'message';
  var data = <String>[];
  await for (final line in chunks.transform(const LineSplitter())) {
    if (line.isEmpty) {
      if (data.isNotEmpty) yield SseEvent(name, data.join('\n'));
      name = 'message';
      data = <String>[];
    } else if (line.startsWith('event:')) {
      name = line.substring(6).trim();
    } else if (line.startsWith('data:')) {
      final value = line.substring(5);
      data.add(value.startsWith(' ') ? value.substring(1) : value);
    }
  }
}
