/// A simple review format: one meal per line, blank line between days.
const customSlots = ['BREAKFAST', 'LUNCH', 'DINNER', 'SNACK'];

Map<String, dynamic> privateMeal(
  String name, {
  Map<String, double> nutrients = const {},
}) {
  final value = name.trim();
  if (value.isEmpty || value.length > 120) {
    throw const FormatException('meal_name');
  }
  if (nutrients.values.any((v) => !v.isFinite || v < 0 || v > 100000)) {
    throw const FormatException('nutrients');
  }
  return {
    'name': value,
    'mode': nutrients.isEmpty ? 'NAME_ONLY' : 'MANUAL',
    if (nutrients.isNotEmpty) 'nutrients': nutrients,
  };
}

/// Normalize digits in numeric fields only. Preserve the original meal names.
String latinDigits(String input) => input.replaceAllMapped(
  RegExp('[٠-٩۰-۹]'),
  (match) => (match[0]!.codeUnitAt(0) & 15).toString(),
);

double? planNumber(String input) {
  final value = latinDigits(input.trim()).replaceAll(RegExp('[٫,،]'), '.');
  if (!RegExp(r'^(?:[0-9]+(?:\.[0-9]{0,3})?|\.[0-9]{1,3})$').hasMatch(value)) {
    return null;
  }
  final parsed = double.tryParse(value);
  return parsed != null && parsed.isFinite ? parsed : null;
}

const _slotNames = <String, String>{
  'فطور': 'BREAKFAST',
  'إفطار': 'BREAKFAST',
  'افطار': 'BREAKFAST',
  'الفطور': 'BREAKFAST',
  'الإفطار': 'BREAKFAST',
  'الافطار': 'BREAKFAST',
  'غداء': 'LUNCH',
  'الغداء': 'LUNCH',
  'عشاء': 'DINNER',
  'العشاء': 'DINNER',
  'سناك': 'SNACK',
  'وجبة خفيفة': 'SNACK',
  'BREAKFAST': 'BREAKFAST',
  'LUNCH': 'LUNCH',
  'DINNER': 'DINNER',
  'SNACK': 'SNACK',
};

/// An unlabelled line needs a choice in the editor before it can be submitted.
List<Map<String, dynamic>> parsePlanDraft(String input) {
  if (input.length > 12000) throw const FormatException('length');
  final result = <Map<String, dynamic>>[];
  var items = <Map<String, dynamic>>[];
  void finishDay() {
    if (items.isEmpty) return;
    result.add({'items': items});
    items = [];
  }

  final clock = RegExp(r'^([0-9٠-٩۰-۹]{1,2}):([0-9٠-٩۰-۹]{2})(?:\s+|$)');
  final heading = RegExp(
    r'^(?:day\s+\d+|اليوم\s+(?:\d+|الأول|الاول|الثاني|الثالث|الرابع|الخامس|السادس|السابع))\s*:?$',
    caseSensitive: false,
  );
  for (final (index, raw) in input.split(RegExp(r'\r?\n')).indexed) {
    var line = raw.trim().replaceFirst(RegExp(r'^[-•*]\s+'), '');
    if (line.isEmpty || heading.hasMatch(latinDigits(line))) {
      finishDay();
      continue;
    }
    Never invalid() => throw FormatException('line', input, index + 1);
    if (items.length >= 20 || result.length >= 31) {
      throw const FormatException('days');
    }
    String? slot;
    String? time;
    if (line.contains('|')) {
      final fields = line.split('|').map((s) => s.trim()).toList();
      if (fields.length != 3) invalid();
      time = fields.first.isEmpty ? null : fields.first;
      slot = _slotNames[fields[1].toUpperCase()];
      if (slot == null) invalid();
      line = fields.last;
    } else {
      // Recognize explicit labels and times in either order.
      for (var i = 0; i < 2; i++) {
        final match = clock.firstMatch(line);
        if (match != null && time == null) {
          time = match[0]!.trim();
          line = line.substring(match.end).trim();
          continue;
        }
        final label = RegExp(r'^([^:：–—-]+?)\s*[:：–—-]\s*').firstMatch(line);
        if (label != null && slot == null) {
          slot = _slotNames[label[1]!.trim().toUpperCase()];
          if (slot != null) line = line.substring(label.end).trim();
        }
      }
    }
    if (time != null) {
      time = latinDigits(time).padLeft(5, '0');
      if (!RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$').hasMatch(time)) invalid();
    }
    if (line.isEmpty || line.length > 120) invalid();
    items.add({
      'meal': privateMeal(line),
      'slot': slot,
      'clock_time': ?time,
      'servings': 1,
    });
  }
  finishDay();
  if (result.isEmpty) throw const FormatException('days');
  return result;
}
