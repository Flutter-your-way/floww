import 'dart:async';

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/wave/wave_message_entrance.dart';
import 'package:floww/config/widgets/wave/wave_streaming_text.dart';

class WaveChunkedBubbles extends StatefulWidget {
  const WaveChunkedBubbles({
    super.key,
    required this.chunks,
    this.reveal = false,
    this.onRevealed,
  });

  final List<String> chunks;
  final bool reveal;
  final VoidCallback? onRevealed;

  @override
  State<WaveChunkedBubbles> createState() => _WaveChunkedBubblesState();
}

class _WaveChunkedBubblesState extends State<WaveChunkedBubbles> {
  late int _shown = widget.reveal ? 1 : widget.chunks.length;
  Timer? _gap;

  @override
  void didUpdateWidget(covariant WaveChunkedBubbles oldWidget) {
    super.didUpdateWidget(oldWidget);
    final finished = oldWidget.reveal && !widget.reveal;
    final changed = oldWidget.chunks.length != widget.chunks.length;
    if (!finished && !changed) return;
    _gap?.cancel();
    _shown = widget.reveal ? _shown : widget.chunks.length;
  }

  void _onChunkRevealed(int index) {
    if (index != _shown - 1) return;
    if (_shown >= widget.chunks.length) {
      widget.onRevealed?.call();
      return;
    }
    _gap?.cancel();
    _gap = Timer(AppMotion.waveChunkGap, () {
      if (mounted) setState(() => _shown++);
    });
  }

  @override
  void dispose() {
    _gap?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = _shown.clamp(0, widget.chunks.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < count; index++)
          Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : AppSpacing.xs),
            child: WaveMessageEntrance(
              animate: widget.reveal && index > 0,
              alignment: Alignment.bottomLeft,
              child: WaveReplyBubble(
                key: ValueKey(index),
                text: widget.chunks[index],
                isFirst: index == 0,
                reveal: widget.reveal,
                onRevealed: () => _onChunkRevealed(index),
              ),
            ),
          ),
      ],
    );
  }
}

class WaveReplyBubble extends StatelessWidget {
  const WaveReplyBubble({
    super.key,
    required this.text,
    this.isFirst = true,
    this.reveal = false,
    this.onRevealed,
  });

  final String text;
  final bool isFirst;
  final bool reveal;
  final VoidCallback? onRevealed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.lg,
      ),
      decoration: AppShapes.decoration(
        color: colors.backgroundSecondary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isFirst ? AppRadius.xl : AppSizes.s6),
          topRight: Radius.circular(AppRadius.xl),
          bottomRight: Radius.circular(AppRadius.xl),
          bottomLeft: Radius.circular(AppSizes.s6),
        ),
        side: BorderSide(color: colors.borderMedium, width: AppSizes.s1),
      ),
      child: WaveStreamingText(
        text: text,
        style: context.textTheme.bodyMedium?.copyWith(
          color: colors.textPrimary,
        ),
        animate: reveal,
        onRevealed: onRevealed,
      ),
    );
  }
}
