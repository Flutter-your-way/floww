import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';

class WaveShimmerText extends StatefulWidget {
  const WaveShimmerText({super.key, required this.text, this.style});

  final String text;
  final TextStyle? style;

  @override
  State<WaveShimmerText> createState() => _WaveShimmerTextState();
}

class _WaveShimmerTextState extends State<WaveShimmerText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.waveThinkingShimmer,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = context.gradients.waveShimmer;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) => gradient.createShader(
          bounds.shift(Offset(bounds.width * (_controller.value * 2 - 1), 0)),
        ),
        child: child,
      ),
      child: Text(
        widget.text,
        style: (widget.style ?? context.textTheme.bodyMedium)?.copyWith(
          color: context.colors.textPrimary,
        ),
      ),
    );
  }
}
