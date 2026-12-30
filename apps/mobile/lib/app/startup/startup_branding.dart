import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/assets/branding_assets.dart';
import 'branding_frame.dart';

const _mark = AssetImage(BrandingAssets.mark);
const _letters = AssetImage(BrandingAssets.wordmarkRemainder);

/// Mounted once above the router. The application builds behind the artwork.
class StartupBranding extends StatefulWidget {
  const StartupBranding({super.key, required this.child});

  final Widget child;

  @override
  State<StartupBranding> createState() => _StartupBrandingState();
}

class _StartupBrandingState extends State<StartupBranding>
    with SingleTickerProviderStateMixin {
  // API 24–30 has a fixed layer-list and no native exit callback.
  static const _channel = OptionalMethodChannel('lk.trippulse.app/startup');
  late final AnimationController _motion;
  bool _started = false;
  bool _finished = false;
  bool _deferred = false;
  bool _released = false;
  bool _ready = false;
  Timer? _watchdog;
  Rect? _nativeMark;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: BrandingFrame.duration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_finished) return;
    if (MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      _finish();
    } else if (!_started) {
      _started = true;
      unawaited(_start());
    }
  }

  void _allowFirstFrame() {
    if (!_deferred) return;
    _deferred = false;
    WidgetsBinding.instance.allowFirstFrame();
  }

  // Also called from didChangeDependencies (already rebuilding) and dispose.
  // No animation or platform reply is needed to unlock the child.
  void _finish() {
    if (_finished) return;
    _finished = true;
    _watchdog?.cancel();
    _motion.stop(canceled: false);
    _allowFirstFrame();
    unawaited(_release());
  }

  Future<void> _start() async {
    final binding = WidgetsBinding.instance;
    binding.deferFirstFrame();
    _deferred = true;
    var failed = false;
    try {
      await Future.wait([
        for (final asset in [_mark, _letters])
          precacheImage(asset, context, onError: (_, _) => failed = true),
      ]).timeout(const Duration(seconds: 2));
    } catch (_) {
      failed = true;
    } finally {
      if (mounted && !_finished) {
        if (failed) {
          setState(_finish);
        } else {
          setState(() => _ready = true);
        }
      }
      _allowFirstFrame();
    }
    if (!mounted || _finished) return;

    // Only a fallback for a lost frame or muted ticker. Never wait for this
    // timer on the normal or reduced-motion paths.
    _watchdog = Timer(const Duration(seconds: 2), () {
      if (mounted && !_finished) setState(_finish);
    });
    // Android cannot deliver the exit listener until a Flutter frame exists.
    await binding.endOfFrame;
    if (!mounted || _finished) return;
    try {
      final values = await _channel
          .invokeListMethod<double>('measure')
          .timeout(const Duration(milliseconds: 350));
      if (mounted && !_finished && values != null && values.length == 3) {
        final ratio = View.of(context).devicePixelRatio;
        setState(() {
          _nativeMark = BrandingFrame.centeredMark(
            Offset(values[0], values[1]) / ratio,
            values[2] / ratio,
          );
        });
        await binding.endOfFrame;
      }
    } on PlatformException {
      // Keep the nominal frame if the system couldn't measure the icon.
    } on TimeoutException {
      // A warm start may have no system splash view.
    } finally {
      unawaited(_release());
    }
    if (mounted && !_finished) {
      await _motion.forward();
      if (mounted && !_finished) setState(_finish);
    }
  }

  Future<void> _release() async {
    if (_released) return;
    _released = true;
    try {
      await _channel.invokeMethod<void>('release');
    } on PlatformException {
      // The independent native timeout still removes the view.
    }
  }

  @override
  void dispose() {
    _finish();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(excluding: !_finished, child: widget.child),
        if (!_finished)
          AbsorbPointer(
            child: _ready
                ? AnimatedBuilder(
                    animation: _motion,
                    builder: (context, _) => BrandingOverlay(
                      frame: BrandingFrame.at(
                        size: MediaQuery.sizeOf(context),
                        padding: MediaQuery.viewPaddingOf(context),
                        progress: _motion.value,
                        nativeMark: _nativeMark,
                      ),
                    ),
                  )
                : const ColoredBox(color: Color(0xFFFFFFFF)),
          ),
      ],
    );
  }
}

class BrandingOverlay extends StatelessWidget {
  const BrandingOverlay({super.key, required this.frame});

  final BrandingFrame frame;

  @override
  Widget build(BuildContext context) {
    final art = Opacity(
      opacity: frame.opacity,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Opacity(
          opacity: frame.inkOpacity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fromRect(
                rect: frame.mark,
                child: const Image(
                  image: _mark,
                  fit: BoxFit.fill,
                  excludeFromSemantics: true,
                ),
              ),
              if (frame.reveal > 0)
                Positioned.fromRect(
                  rect: frame.remainder,
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (bounds) {
                      // Move a soft edge across the original, unwarped lettering.
                      final edge = -1.24 + 2.24 * frame.reveal;
                      return LinearGradient(
                        begin: Alignment(edge, 0),
                        end: Alignment(edge + .24, 0),
                        colors: const [Color(0xFFFFFFFF), Color(0x00FFFFFF)],
                      ).createShader(bounds);
                    },
                    child: const Image(
                      image: _letters,
                      fit: BoxFit.fill,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (frame.opacity < .5) return art;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0x00000000),
        systemNavigationBarColor: const Color(0x00000000),
      ),
      child: art,
    );
  }
}
