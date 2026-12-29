import 'package:flutter/widgets.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_motion.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_renderer.dart';

class AnatomyPainter extends CustomPainter {
  AnatomyPainter({
    required this.renderer,
    required this.motion,
    required this.shading,
    this.pulse,
    this.focus,
    this.silhouette,
    this.floorRing,
  }) : super(repaint: Listenable.merge([motion, pulse, focus]));

  final AnatomyRenderer renderer;
  final AnatomyMotion motion;
  final AnatomyShading shading;
  final Animation<double>? pulse;
  final Animation<double>? focus;
  final AnatomySilhouette? silhouette;
  final AnatomyFloorRing? floorRing;

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = this.pulse;
    final focus = this.focus;
    renderer.paint(
      canvas,
      size,
      motion.camera,
      shading,
      pulse: pulse == null
          ? 0
          : AppMotion.anatomyPulseCurve.transform(pulse.value),
      focus: focus == null
          ? 1
          : AppMotion.anatomyFocusCurve.transform(focus.value),
      reveal: motion.reveal,
      floorRing: floorRing,
    );
    final silhouette = this.silhouette;
    if (silhouette != null) renderer.trace(silhouette, size);
  }

  @override
  bool shouldRepaint(AnatomyPainter oldDelegate) =>
      oldDelegate.renderer != renderer ||
      oldDelegate.motion != motion ||
      oldDelegate.shading != shading ||
      oldDelegate.pulse != pulse ||
      oldDelegate.focus != focus ||
      oldDelegate.silhouette != silhouette ||
      oldDelegate.floorRing != floorRing;
}
