import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class FillWidthFit extends SingleChildRenderObjectWidget {
  const FillWidthFit({super.key, super.child});

  @override
  RenderFillWidthFit createRenderObject(BuildContext context) =>
      RenderFillWidthFit();
}

class RenderFillWidthFit extends RenderProxyBox {
  double _scale = 1;

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.biggest;

  @override
  void performLayout() {
    final child = this.child;
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    size = constraints.biggest;
    if (child == null) {
      _scale = 1;
      return;
    }
    final natural = child.getMinIntrinsicHeight(width);
    _scale = natural > height && natural > 0 ? height / natural : 1;
    child.layout(
      BoxConstraints.tightFor(width: width / _scale, height: height / _scale),
      parentUsesSize: true,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    if (_scale == 1) {
      layer = null;
      context.paintChild(child, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(child, offset),
      oldLayer: layer is TransformLayer ? layer as TransformLayer : null,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }
}
