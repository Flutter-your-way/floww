import 'package:flutter/widgets.dart';

abstract final class HabitEmoji {
  static const String _source =
      r'\p{Emoji_Presentation}|\p{Emoji}\uFE0F|\u20E3';

  static final RegExp _pattern = RegExp(_source, unicode: true);

  static String? lastIn(String text) =>
      text.characters.where(_pattern.hasMatch).lastOrNull;
}
