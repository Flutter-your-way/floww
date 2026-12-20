import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/frames/frame_settle.dart';
import 'package:floww/core/auth/widgets/splash_mark.dart';

class SplashZoomTransition extends StatefulWidget {
  const SplashZoomTransition({super.key, required this.child});

  final Widget child;

  @override
  State<SplashZoomTransition> createState() => _SplashZoomTransitionState();
}

class _SplashZoomTransitionState extends State<SplashZoomTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _zoom = AnimationController(
    vsync: this,
    duration: AppMotion.splashExit,
  );
  static const ValueKey<String> _pageKey = ValueKey('splash_page');

  final SnapshotController _snapshot = SnapshotController();
  final ui.Image _glow = SplashMark.renderGlow(AppColorTokens.flow.primary);
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    await FrameSettle.wait(AppMotion.splashPageLimit);
    if (!mounted) return;
    _snapshot.allowSnapshotting = true;
    await _zoom.forward().orCancel.catchError((_) {});
    if (!mounted) return;
    _snapshot.allowSnapshotting = false;
    setState(() => _opened = true);
  }

  @override
  void dispose() {
    _zoom.dispose();
    _snapshot.dispose();
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gradients = AppGradientTokens.flow;
    return AnimatedBuilder(
      animation: _zoom,
      child: SnapshotWidget(
        controller: _snapshot,
        mode: SnapshotMode.permissive,
        child: TickerMode(
          enabled: _opened,
          child: RepaintBoundary(child: widget.child),
        ),
      ),
      builder: (context, page) {
        final progress = _zoom.value;
        final done = _zoom.isCompleted;
        return AbsorbPointer(
          absorbing: !done,
          child: Stack(
            fit: StackFit.expand,
            children: [
              done
                  ? const SizedBox.shrink()
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: gradients.mainBackground,
                      ),
                    ),
              ClipPath(
                key: _pageKey,
                clipBehavior: done ? Clip.none : Clip.antiAlias,
                clipper: _SplashZoomClipper(progress),
                child: Transform.scale(
                  scale: ui.lerpDouble(
                    AppMotion.splashPageStartScale,
                    1,
                    AppMotion.splashPageSettle.transform(progress),
                  ),
                  child: page,
                ),
              ),
              if (!done)
                CustomPaint(
                  painter: _SplashZoomPainter(
                    progress: progress,
                    fill: gradients.full,
                    rim: AppColorTokens.flow.primary,
                    glow: _glow,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

double _zoomAt(Size size, double progress) {
  final dip = AppMotion.splashZoomDip.transform(progress);
  final travel = AppMotion.splashZoom.transform(progress);
  final settle = 1 - (1 - AppMotion.splashZoomDipScale) * dip;
  final cover =
      SplashMark.zoomToCover(size, AppSizes.s96) / AppMotion.splashZoomDipScale;
  return settle * pow(cover, travel).toDouble();
}

class _SplashZoomClipper extends CustomClipper<Path> {
  const _SplashZoomClipper(this.progress);

  final double progress;

  @override
  Path getClip(Size size) => SplashMark.path.transform(
    SplashMark.zoomMatrix(size, AppSizes.s96, _zoomAt(size, progress)).storage,
  );

  @override
  bool shouldReclip(_SplashZoomClipper oldClipper) =>
      oldClipper.progress != progress;
}

class _SplashZoomPainter extends CustomPainter {
  const _SplashZoomPainter({
    required this.progress,
    required this.fill,
    required this.rim,
    required this.glow,
  });

  final double progress;
  final Gradient fill;
  final Color rim;
  final ui.Image glow;

  @override
  void paint(Canvas canvas, Size size) {
    final zoom = _zoomAt(size, progress);
    final scale = SplashMark.zoomScale(AppSizes.s96, zoom);
    final fillOpacity = 1 - AppMotion.splashZoomReveal.transform(progress);
    final rimOpacity = AppMotion.splashZoomRim.transform(progress);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..transform(SplashMark.zoomMatrix(size, AppSizes.s96, zoom).storage);
    SplashMark.paintGlow(canvas, glow, fillOpacity);
    if (rimOpacity > 0) {
      canvas.drawPath(
        SplashMark.path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = AppSizes.s3 / scale
          ..color = rim.withValues(alpha: rimOpacity),
      );
    }
    if (fillOpacity > 0) {
      canvas.drawPath(
        SplashMark.path,
        Paint()
          ..shader = fill.createShader(SplashMark.bounds)
          ..color = rim.withValues(alpha: fillOpacity),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SplashZoomPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.fill != fill ||
      oldDelegate.rim != rim ||
      oldDelegate.glow != glow;
}
