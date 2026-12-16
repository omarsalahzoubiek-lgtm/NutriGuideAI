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

List<Map<String, dynamic>> parsePlanDraft(String input) {
  if (input.length > 12000) throw const FormatException('length');
  final result = <Map<String, dynamic>>[];
  var items = <Map<String, dynamic>>[];
  void finishDay() {
    if (items.isEmpty) return;
    if (items.length > 20) throw const FormatException('day_size');
    result.add({'items': items});
    items = [];
  }

  for (final raw in input.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty) {
      finishDay();
      continue;
    }
    final fields = line.split('|').map((s) => s.trim()).toList();
    if (fields.length != 1 && fields.length != 3) {
      throw const FormatException('line_format');
    }
    final slot = fields.length == 3 ? fields[1].toUpperCase() : 'SNACK';
    final time = fields.length == 3 ? fields[0] : '';
    if (!customSlots.contains(slot) ||
        (time.isNotEmpty &&
            !RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$').hasMatch(time))) {
      throw const FormatException('slot_time');
    }
    items.add({
      'meal': privateMeal(fields.last),
      'slot': slot,
      if (time.isNotEmpty) 'clock_time': time,
      'servings': 1,
    });
  }
  finishDay();
  if (result.isEmpty || result.length > 31) {
    throw const FormatException('days');
  }
  return result;
}
