import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/wave/wave_streaming_text.dart';

class WaveSpeechBubble extends StatelessWidget {
  const WaveSpeechBubble({
    super.key,
    required this.text,
    this.animate = true,
    this.onRevealed,
    this.revealPerWord = AppMotion.waveRevealPerWord,
  });

  final String text;
  final bool animate;
  final VoidCallback? onRevealed;
  final Duration revealPerWord;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final gradients = context.gradients;
    const shape = _SpeechBubbleBorder(
      radius: AppRadius.xl,
      tailWidth: AppGlass.bubbleTailWidth,
      tailHeight: AppGlass.bubbleTailHeight,
    );

    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: shape,
                color: colors.backgroundSecondary.withValues(
                  alpha: AppGlass.bubbleTintOpacity,
                ),
                shadows: [
                  BoxShadow(
                    color: colors.primary.withValues(
                      alpha: AppGlass.bubbleGlowOpacity,
                    ),
                    blurRadius: AppGlass.indicatorGlowBlur,
                  ),
                ],
              ),
              child: ClipPath(
                clipper: const ShapeBorderClipper(shape: shape),
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: gradients.orbLight),
                  child: DecoratedBox(
                    decoration: BoxDecoration(gradient: gradients.glassFill),
                    child: CustomPaint(
                      painter: _BubbleRimPainter(
                        shape: shape,
                        rim: gradients.glassRim,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xl2,
            right: AppSpacing.xl2,
            top: AppGlass.bubbleTailHeight + AppSpacing.lg,
            bottom: AppSpacing.lg,
          ),
          child: RepaintBoundary(
            child: WaveStreamingText(
              text: text,
              textAlign: TextAlign.center,
              animate: animate,
              onRevealed: onRevealed,
              revealPerWord: revealPerWord,
              style: AppTypography.bodyLargeSemiBoldTall.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BubbleRimPainter extends CustomPainter {
  const _BubbleRimPainter({required this.shape, required this.rim});

  final ShapeBorder shape;
  final Gradient rim;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawPath(
      shape.getOuterPath(rect.deflate(AppGlass.rimWidth / 2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppGlass.rimWidth
        ..shader = rim.createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_BubbleRimPainter oldDelegate) =>
      oldDelegate.shape != shape || oldDelegate.rim != rim;
}

class _SpeechBubbleBorder extends ShapeBorder {
  const _SpeechBubbleBorder({
    required this.radius,
    required this.tailWidth,
    required this.tailHeight,
  });

  static const double _tailShoulder = 0.2;

  final double radius;
  final double tailWidth;
  final double tailHeight;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final bodyTop = rect.top + tailHeight;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTRB(rect.left, bodyTop, rect.right, rect.bottom),
      Radius.circular(radius),
    );
    final center = rect.center.dx;
    final half = tailWidth / 2;
    final tail = Path()
      ..moveTo(center - half, bodyTop + AppSizes.s1)
      ..quadraticBezierTo(
        center - tailWidth * _tailShoulder,
        bodyTop,
        center,
        rect.top,
      )
      ..quadraticBezierTo(
        center + tailWidth * _tailShoulder,
        bodyTop,
        center + half,
        bodyTop + AppSizes.s1,
      )
      ..close();
    return Path.combine(PathOperation.union, Path()..addRRect(body), tail);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => _SpeechBubbleBorder(
    radius: radius * t,
    tailWidth: tailWidth * t,
    tailHeight: tailHeight * t,
  );
}
