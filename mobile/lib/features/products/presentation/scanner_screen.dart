import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/motion.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/emoji.dart';
import '../domain/product.dart';
import 'product_sheet.dart';
import 'scan_camera.dart';

/// «امسح منتجًا»: full-screen camera with a scan frame, torch, manual
/// entry and the recent scans. The camera is explained once before use.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  static const debounce = Duration(seconds: 2);

  final _torch = ValueNotifier<bool>(false);
  final _paused = ValueNotifier<bool>(false);
  bool? _rationaleSeen;
  String? _lastCode;
  DateTime? _lastAt;
  var _open = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadRationale());
  }

  Future<void> _loadRationale() async {
    final seen = await ref.read(cameraRationaleProvider).seen();
    if (mounted) {
      setState(() => _rationaleSeen = seen);
    }
  }

  @override
  void dispose() {
    _torch.dispose();
    _paused.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seen = _rationaleSeen;
    if (seen == null) {
      return const AppScaffold(body: SizedBox.shrink());
    }
    if (!seen) {
      return _Rationale(
        onContinue: () async {
          await ref.read(cameraRationaleProvider).accept();
          if (mounted) {
            setState(() => _rationaleSeen = true);
          }
        },
        onManual: () => unawaited(_manual()),
      );
    }
    final l10n = AppLocalizations.of(context);
    final camera = ref.watch(scanCameraProvider);
    return AppScaffold(
      key: const Key('scanner-screen'),
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          camera.build(
            onCode: _onCode,
            torch: _torch,
            paused: _paused,
            denied: (BuildContext context) => _Denied(onManual: _manual),
          ),
          const IgnorePointer(child: ScanFrame()),
          SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 8, 0),
                  child: Row(
                    children: <Widget>[
                      _RoundButton(
                        key: const Key('scanner-close'),
                        icon: Icons.close_rounded,
                        label: MaterialLocalizations.of(context)
                            .closeButtonTooltip,
                        onTap: () => context.pop(),
                      ),
                      const Spacer(),
                      _RoundButton(
                        key: const Key('scanner-history'),
                        icon: Icons.history_rounded,
                        label: l10n.scanHistory,
                        onTap: () => unawaited(_history()),
                      ),
                      const SizedBox(width: 8),
                      ValueListenableBuilder<bool>(
                        valueListenable: _torch,
                        builder: (BuildContext context, bool on, Widget? _) {
                          return _RoundButton(
                            key: const Key('scanner-torch'),
                            icon: on
                                ? Icons.flashlight_on_rounded
                                : Icons.flashlight_off_rounded,
                            label: l10n.scanTorch,
                            selected: on,
                            onTap: () => _torch.value = !on,
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  l10n.scanHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 24),
                  child: FilledButton.tonalIcon(
                    key: const Key('scanner-manual'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: () => unawaited(_manual()),
                    icon: const Icon(Icons.keyboard_alt_outlined),
                    label: Text(l10n.scanManual),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _onCode(String code) {
    final now = DateTime.now();
    final last = _lastAt;
    if (_open ||
        (code == _lastCode &&
            last != null &&
            now.difference(last) < debounce)) {
      return;
    }
    if (!validBarcode(code)) {
      return;
    }
    _lastCode = code;
    _lastAt = now;
    unawaited(HapticFeedback.mediumImpact());
    unawaited(SystemSound.play(SystemSoundType.click));
    unawaited(_show(code));
  }

  Future<void> _show(String code) async {
    _open = true;
    _paused.value = true;
    try {
      await showProductSheet(context, barcode: code);
    } finally {
      _open = false;
      _lastAt = DateTime.now();
      if (mounted) {
        _paused.value = false;
      }
    }
  }

  Future<void> _manual() async {
    final code = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => const ManualBarcodeDialog(),
    );
    if (code != null && mounted) {
      await _show(code);
    }
  }

  Future<void> _history() async {
    _paused.value = true;
    await context.push<void>('/scan/history');
    if (mounted) {
      _paused.value = false;
    }
  }
}

/// The rounded frame with its corner marks; it breathes gently unless the
/// phone asks for reduced motion.
class ScanFrame extends StatefulWidget {
  const ScanFrame({super.key});

  @override
  State<ScanFrame> createState() => _ScanFrameState();
}

class _ScanFrameState extends State<ScanFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (animationsEnabled(context)) {
      if (!_pulse.isAnimating) {
        unawaited(_pulse.repeat(reverse: true));
      }
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final width = (constraints.maxWidth * 0.78).clamp(200.0, 360.0);
        final height = width * 0.62;
        return Stack(
          children: <Widget>[
            ColorFiltered(
              colorFilter: const ColorFilter.mode(
                Colors.black54,
                BlendMode.srcOut,
              ),
              child: Stack(
                children: <Widget>[
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      backgroundBlendMode: BlendMode.dstOut,
                    ),
                  ),
                  Center(
                    child: Container(
                      width: width,
                      height: height,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Center(
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (BuildContext context, Widget? child) {
                  final t = Curves.easeInOut.transform(_pulse.value);
                  return Transform.scale(scale: 1 + 0.03 * t, child: child);
                },
                child: CustomPaint(
                  key: const Key('scan-frame'),
                  size: Size(width, height),
                  painter: _CornerPainter(color: colors.brand2),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CornerPainter extends CustomPainter {
  _CornerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const arm = 34.0;
    const radius = 24.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final w = size.width;
    final h = size.height;
    final corners = <Path>[
      Path()
        ..moveTo(0, arm)
        ..lineTo(0, radius)
        ..arcToPoint(
          const Offset(radius, 0),
          radius: const Radius.circular(radius),
        )
        ..lineTo(arm, 0),
      Path()
        ..moveTo(w - arm, 0)
        ..lineTo(w - radius, 0)
        ..arcToPoint(Offset(w, radius), radius: const Radius.circular(radius))
        ..lineTo(w, arm),
      Path()
        ..moveTo(w, h - arm)
        ..lineTo(w, h - radius)
        ..arcToPoint(
          Offset(w - radius, h),
          radius: const Radius.circular(radius),
        )
        ..lineTo(w - arm, h),
      Path()
        ..moveTo(arm, h)
        ..lineTo(radius, h)
        ..arcToPoint(
          Offset(0, h - radius),
          radius: const Radius.circular(radius),
        )
        ..lineTo(0, h - arm),
    ];
    for (final corner in corners) {
      canvas.drawPath(corner, paint);
    }
  }

  @override
  bool shouldRepaint(_CornerPainter oldDelegate) => oldDelegate.color != color;
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.brand : Colors.black38,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(icon, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _Rationale extends StatelessWidget {
  const _Rationale({required this.onContinue, required this.onManual});

  final Future<void> Function() onContinue;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return AppScaffold(
      key: const Key('camera-rationale'),
      backgroundColor: colors.bg,
      appBar: AppBar(backgroundColor: colors.bg, title: Text(l10n.scanTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Spacer(),
              Center(
                child: Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: colors.heroGradient,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.qr_code_scanner_rounded,
                    size: 64,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.cameraWhyTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Emoji('shield', size: 22),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.cameraWhyBody,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: colors.fg2),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              FilledButton(
                key: const Key('camera-continue'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => unawaited(onContinue()),
                child: Text(l10n.cameraAllow),
              ),
              const SizedBox(height: 8),
              TextButton(
                key: const Key('camera-manual'),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: onManual,
                child: Text(l10n.scanManual),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Denied extends StatelessWidget {
  const _Denied({required this.onManual});

  final Future<void> Function() onManual;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      key: const Key('camera-denied'),
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.no_photography_outlined,
                color: Colors.white,
                size: 56,
              ),
              const SizedBox(height: 14),
              Text(
                l10n.cameraDenied,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
                onPressed: () => unawaited(onManual()),
                child: Text(l10n.scanManual),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Types a barcode; returns it only when its check digit is right.
class ManualBarcodeDialog extends StatefulWidget {
  const ManualBarcodeDialog({super.key});

  @override
  State<ManualBarcodeDialog> createState() => _ManualBarcodeDialogState();
}

class _ManualBarcodeDialogState extends State<ManualBarcodeDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _controller.text.trim();
    if (!validBarcode(code)) {
      setState(() => _error = AppLocalizations.of(context).scanInvalidCode);
      return;
    }
    Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      key: const Key('manual-barcode'),
      title: Text(l10n.scanManualTitle),
      content: TextField(
        key: const Key('manual-barcode-field'),
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        textDirection: TextDirection.ltr,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(14),
        ],
        style: const TextStyle(fontSize: 18),
        decoration: InputDecoration(
          hintText: l10n.scanManualHint,
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: <Widget>[
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('manual-barcode-go'),
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: _submit,
          child: Text(l10n.scanManualGo),
        ),
      ],
    );
  }
}
