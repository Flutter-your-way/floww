import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_constants.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/dates/date_change_direction.dart';
import 'package:floww/config/widgets/headers/screen_eyebrow.dart';

class ScreenTitle extends StatelessWidget {
  const ScreenTitle({
    super.key,
    required this.eyebrow,
    required this.title,
    this.eyebrowDirection,
    this.scaleTitleToFit = false,
    this.compact = false,
  });

  final String eyebrow;
  final String title;
  final DateChangeDirection? eyebrowDirection;
  final bool scaleTitleToFit;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final titleText = Text(
      title,
      maxLines: AppLimits.displayNameMaxLines,
      overflow: TextOverflow.ellipsis,
      style:
          (compact
                  ? AppTypography.heading3SmallExtraBoldItalic
                  : AppTypography.heading3ExtraBoldItalic)
              .copyWith(color: context.colors.textPrimary),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ScreenEyebrow(
          text: eyebrow,
          direction: eyebrowDirection,
          compact: compact,
        ),
        if (scaleTitleToFit)
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: titleText,
          )
        else
          titleText,
      ],
    );
  }
}
