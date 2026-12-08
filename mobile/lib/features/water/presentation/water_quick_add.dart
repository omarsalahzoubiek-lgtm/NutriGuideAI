import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/glass.dart';
import '../../../core/ui/kit.dart' show mixColor;
import '../../plan/presentation/plan_format.dart';
import '../domain/water.dart';
import 'water_add_sheet.dart';

/// One control shared by Today and Water. Tapping always opens a picker.
/// Holding reveals the same four amounts; only release over an amount logs
/// it. Releasing outside or cancelling the pointer never records a glass.
class WaterQuickAddButton extends ConsumerStatefulWidget {
  const WaterQuickAddButton({
    this.compact = false,
    this.child,
    this.semanticsLabel,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    super.key,
  });

  final bool compact;

  /// A larger logging surface may use exactly the same gesture and save
  /// behavior as the compact button. Keep secondary actions outside it.
  final Widget? child;
  final String? semanticsLabel;
  final BorderRadius borderRadius;

  @override
  ConsumerState<WaterQuickAddButton> createState() =>
      _WaterQuickAddButtonState();
}

class _WaterQuickAddButtonState extends ConsumerState<WaterQuickAddButton> {
  final _optionKeys = <int, GlobalKey>{
    for (final amount in waterQuickAmounts) amount: GlobalKey(),
  };
  OverlayEntry? _overlay;
  Rect? _panelRect;
  Offset? _pressOrigin;
  var _dragActivated = false;
  int? _selected;
  var _busy = false;
  var _pickerOpen = false;
  var _rowHeight = 52.0;
  var _headingHeight = 96.0;
  late TextStyle _titleStyle;
  late TextStyle _hintStyle;

  Future<void> _openPicker() async {
    if (_busy || _pickerOpen || _overlay != null) return;
    setState(() => _pickerOpen = true);
    try {
      await showWaterAmountSheet(context);
    } finally {
      if (mounted) setState(() => _pickerOpen = false);
    }
  }

  Future<void> _save(int amount) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await saveWaterAmount(context, ref, amount);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _start(LongPressStartDetails details) {
    if (_busy || _pickerOpen || _overlay != null) return;
    final overlay = Overlay.of(context, rootOverlay: true);
    final overlayBox = overlay.context.findRenderObject();
    final buttonBox = context.findRenderObject();
    if (overlayBox is! RenderBox || buttonBox is! RenderBox) return;
    final media = MediaQuery.of(context);
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    final width = math.min(292.0, overlayBox.size.width - 24);
    final bodyStyle = Theme.of(context).textTheme.bodyMedium!;
    _titleStyle = bodyStyle.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: colors.fg,
    );
    _hintStyle = bodyStyle.copyWith(fontSize: 12, color: colors.fg2);
    double textHeight(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: media.textScaler,
        locale: Localizations.localeOf(context),
      )..layout(maxWidth: width - 36);
      final height = painter.height;
      painter.dispose();
      return height;
    }

    final extraText = math.max(0.0, media.textScaler.scale(16) - 16);
    _rowHeight = 52 + extraText * 2;
    _headingHeight =
        (19 +
                textHeight(l10n.waterChooseAmount, _titleStyle) +
                textHeight(l10n.waterDragHint, _hintStyle))
            .ceilToDouble();
    final height = 16 + _headingHeight + _rowHeight * waterQuickAmounts.length;
    final usableHeight = overlayBox.size.height - media.padding.vertical - 24;
    if (height > usableHeight) {
      // Large text and short windows keep the fully scrollable tap picker.
      unawaited(_openPicker());
      return;
    }
    final buttonTop = overlayBox.globalToLocal(
      buttonBox.localToGlobal(Offset.zero),
    );
    final buttonBottom = buttonTop.dy + buttonBox.size.height;
    final minTop = media.padding.top + 12;
    final maxTop = overlayBox.size.height - media.padding.bottom - height - 12;
    final preferredTop = buttonTop.dy - height - 10;
    final top = (preferredTop >= minTop ? preferredTop : buttonBottom + 10)
        .clamp(minTop, maxTop)
        .toDouble();
    final left = (buttonTop.dx + buttonBox.size.width / 2 - width / 2)
        .clamp(12.0, overlayBox.size.width - width - 12)
        .toDouble();
    _panelRect = Rect.fromLTWH(left, top, width, height);
    _pressOrigin = details.globalPosition;
    _dragActivated = false;
    _selected = null;
    _overlay = OverlayEntry(builder: _buildOverlay);
    overlay.insert(_overlay!);
    unawaited(HapticFeedback.selectionClick());
  }

  int? _amountAt(Offset globalPosition) {
    for (final entry in _optionKeys.entries) {
      final box = entry.value.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) continue;
      if ((Offset.zero & box.size).contains(
        box.globalToLocal(globalPosition),
      )) {
        return entry.key;
      }
    }
    return null;
  }

  void _move(LongPressMoveUpdateDetails details) {
    if (_overlay == null) return;
    if (!_dragActivated) {
      final origin = _pressOrigin;
      if (origin == null ||
          (details.globalPosition - origin).distance <= kTouchSlop) {
        return;
      }
      _dragActivated = true;
    }
    final next = _amountAt(details.globalPosition);
    if (next == _selected) return;
    _selected = next;
    _overlay!.markNeedsBuild();
    if (next != null) unawaited(HapticFeedback.selectionClick());
  }

  void _end(LongPressEndDetails details) {
    if (_overlay == null) return;
    // A large logging surface may sit behind the picker. Holding still and
    // releasing must not accidentally choose the row drawn over the finger.
    final released = _amountAt(details.globalPosition);
    final amount = _selected != null && released == _selected ? released : null;
    _removeOverlay();
    if (amount != null && mounted) unawaited(_save(amount));
  }

  void _removeOverlay() {
    _overlay?.remove();
    _overlay?.dispose();
    _overlay = null;
    _panelRect = null;
    _pressOrigin = null;
    _dragActivated = false;
    _selected = null;
  }

  @override
  void deactivate() {
    _removeOverlay();
    super.deactivate();
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  Widget _buildOverlay(BuildContext overlayContext) {
    final rect = _panelRect!;
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    return Positioned.fill(
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              children: <Widget>[
                const Positioned.fill(
                  child: ColoredBox(color: Color(0x33000000)),
                ),
                Positioned.fromRect(
                  rect: rect,
                  child: DecoratedBox(
                    key: const Key('water-drag-picker'),
                    decoration: softGlassSurfaceDecoration(colors, radius: 24),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          SizedBox(
                            height: _headingHeight,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.waterChooseAmount,
                                    style: _titleStyle,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(l10n.waterDragHint, style: _hintStyle),
                                ],
                              ),
                            ),
                          ),
                          for (final amount in waterQuickAmounts)
                            SizedBox(
                              key: _optionKeys[amount],
                              height: _rowHeight,
                              child: DecoratedBox(
                                key: Key('water-drag-$amount'),
                                decoration: _selected == amount
                                    ? softGlassSelectionDecoration(
                                        colors,
                                        radius: 16,
                                      )
                                    : const BoxDecoration(),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  child: Row(
                                    children: <Widget>[
                                      Icon(
                                        Icons.water_drop_rounded,
                                        color: colors.water,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          l10n.waterAmountMl(
                                            formatWhole(context, amount),
                                          ),
                                          style: colors.numeric.copyWith(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            color: colors.fg,
                                          ),
                                        ),
                                      ),
                                      if (_selected == amount)
                                        Icon(
                                          Icons.check_rounded,
                                          color: colors.brand,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final enabled = !_busy && !_pickerOpen;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticsLabel ?? l10n.quickWater,
      hint: l10n.waterQuickHint,
      onTap: enabled ? () => unawaited(_openPicker()) : null,
      onLongPress: enabled ? () => unawaited(_openPicker()) : null,
      child: ExcludeSemantics(
        child: GestureDetector(
          excludeFromSemantics: true,
          onLongPressStart: enabled ? _start : null,
          onLongPressMoveUpdate: enabled ? _move : null,
          onLongPressEnd: enabled ? _end : null,
          onLongPressCancel: _removeOverlay,
          child: widget.child != null
              ? InkWell(
                  borderRadius: widget.borderRadius,
                  onTap: enabled ? () => unawaited(_openPicker()) : null,
                  child: Stack(
                    children: <Widget>[
                      Opacity(opacity: _busy ? 0.55 : 1, child: widget.child!),
                      if (_busy)
                        const Positioned.fill(
                          child: Center(
                            child: SizedBox.square(
                              dimension: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                    ],
                  ),
                )
              : FilledButton.tonal(
                  onPressed: enabled ? () => unawaited(_openPicker()) : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: EdgeInsets.symmetric(
                      horizontal: widget.compact ? 12 : 16,
                      vertical: 12,
                    ),
                    backgroundColor: mixColor(
                      colors.water,
                      0.13,
                      colors.surface,
                    ),
                    foregroundColor: Color.lerp(colors.water, colors.fg, 0.45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : widget.compact
                      ? const Icon(Icons.add_rounded, size: 24)
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(Icons.add_rounded, size: 22),
                            const SizedBox(width: 8),
                            Flexible(child: Text(l10n.quickWater)),
                          ],
                        ),
                ),
        ),
      ),
    );
  }
}
