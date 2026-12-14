import 'package:flutter/material.dart';

import 'package:floww/config/widgets/wave/wave_chunked_bubbles.dart';
import 'package:floww/core/wave/widgets/wave_reply_frame.dart';

class WaveReplyCard extends StatelessWidget {
  const WaveReplyCard({
    super.key,
    required this.chunks,
    this.reveal = false,
    this.onRevealed,
    this.footer,
    this.showAvatar = true,
  });

  final List<String> chunks;
  final bool reveal;
  final VoidCallback? onRevealed;
  final Widget? footer;
  final bool showAvatar;

  @override
  Widget build(BuildContext context) {
    return WaveReplyFrame(
      footer: footer,
      showAvatar: showAvatar,
      child: WaveChunkedBubbles(
        chunks: chunks,
        reveal: reveal,
        onRevealed: onRevealed,
      ),
    );
  }
}
