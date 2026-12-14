import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/constants/app_icons.dart';

class CustomProgressWidget extends StatefulWidget {
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final String mainText;
  final String? suffixText;
  final TextStyle? mainTextStyle;
  final TextStyle? suffixTextStyle;

  const CustomProgressWidget({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.onDecrease,
    required this.onIncrease,
    required this.mainText,
    this.suffixText,
    this.mainTextStyle,
    this.suffixTextStyle,
  });

  @override
  State<CustomProgressWidget> createState() => _CustomProgressWidgetState();
}

class _CustomProgressWidgetState extends State<CustomProgressWidget> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildValueDisplay(),
        const SizedBox(height: 32),
        Row(
          children: [
            CircularHeaderButton(
              icon: AppIcons.minus,
              onPressed: widget.value > widget.min ? widget.onDecrease : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: CustomPillSlider(
                value: widget.value,
                min: widget.min,
                max: widget.max,
                onChanged: widget.onChanged,
              ),
            ),
            const SizedBox(width: 16),
            CircularHeaderButton(
              icon: AppIcons.plus,
              onPressed: widget.value < widget.max ? widget.onIncrease : null,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildValueDisplay() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          widget.mainText,
          style:
              widget.mainTextStyle?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ) ??
              const TextStyle(
                fontSize: 64,
                height: 1.0,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: 'PlusJakartaSans',
                fontFeatures: [FontFeature.tabularFigures()],
              ),
        ),
        if (widget.suffixText != null) ...[
          const SizedBox(width: 8),
          Text(
            widget.suffixText!,
            style:
                widget.suffixTextStyle ??
                const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF919191),
                  fontFamily: 'HankenGrotesk',
                ),
          ),
        ],
      ],
    );
  }
}

class CustomPillSlider extends StatefulWidget {
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const CustomPillSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  State<CustomPillSlider> createState() => _CustomPillSliderState();
}

class _CustomPillSliderState extends State<CustomPillSlider>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glide = AnimationController(
    vsync: this,
    duration: AppMotion.sliderGlide,
  )..addListener(_onGlide);
  double? _dragValue;
  double? _settleFrom;

  @override
  void dispose() {
    _glide.dispose();
    super.dispose();
  }

  void _onGlide() => setState(() {});

  double get _displayValue {
    final drag = _dragValue;
    if (drag != null) return drag;
    final from = _settleFrom;
    if (from == null || !_glide.isAnimating) return widget.value;
    final t = AppMotion.sliderGlideCurve.transform(_glide.value);
    return from + (widget.value - from) * t;
  }

  double _valueAt(double localPosition, double trackWidth) {
    const double thumbWidth = 35.0;
    final double maxThumbX = trackWidth - thumbWidth;
    final double relativeX = localPosition - (thumbWidth / 2);
    final double fraction = (relativeX / maxThumbX).clamp(0.0, 1.0);
    return widget.min + fraction * (widget.max - widget.min);
  }

  void _updateValue(double localPosition, double trackWidth) {
    _glide.stop();
    final value = _valueAt(localPosition, trackWidth);
    setState(() => _dragValue = value);
    widget.onChanged(value);
  }

  void _endDrag() {
    final from = _dragValue;
    if (from == null) return;
    _dragValue = null;
    _settleFrom = from;
    _glide.forward(from: 0);
  }

  void _glideTo(double localPosition, double trackWidth) {
    _settleFrom = _displayValue;
    widget.onChanged(_valueAt(localPosition, trackWidth));
    _glide.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final fraction = ((_displayValue - widget.min) / (widget.max - widget.min))
        .clamp(0.0, 1.0);
    final themeColors = context.colors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double trackWidth = constraints.maxWidth;
        const double thumbWidth = 35.0;
        const double thumbHeight = 24.0;
        const double trackHeight = 6.0;

        final double maxThumbX = trackWidth - thumbWidth;
        final double thumbX = maxThumbX * fraction;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (details) {
            _updateValue(details.localPosition.dx, trackWidth);
          },
          onHorizontalDragUpdate: (details) {
            _updateValue(details.localPosition.dx, trackWidth);
          },
          onHorizontalDragEnd: (_) => _endDrag(),
          onHorizontalDragCancel: _endDrag,
          onTapUp: (details) {
            _glideTo(details.localPosition.dx, trackWidth);
          },
          child: SizedBox(
            height: thumbHeight,
            width: trackWidth,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                // Inactive track
                Container(
                  height: trackHeight,
                  width: trackWidth,
                  decoration: AppShapes.decoration(
                    color: const Color(0xFF23221A),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                // Active track (gradient)
                Container(
                  height: trackHeight,
                  width: thumbX + (thumbWidth / 2),
                  decoration: AppShapes.decoration(
                    gradient: LinearGradient(
                      colors: [const Color(0xFF84CC16), themeColors.primary],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                // Thumb
                Positioned(
                  left: thumbX,
                  child: Container(
                    width: thumbWidth,
                    height: thumbHeight,
                    decoration: AppShapes.decoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
