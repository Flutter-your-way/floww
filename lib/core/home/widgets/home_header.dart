import 'package:flutter/material.dart';
import 'package:floww/config/widgets/headers/profile_title_header.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.greeting,
    required this.userName,
    required this.streakCount,
    this.avatarUrl,
    this.avatarInitial,
    this.onAvatarTap,
    this.onStreakTap,
    this.action,
    this.accessory,
  });

  final Widget? action;
  final Widget? accessory;

  final String greeting;
  final String userName;
  final int streakCount;
  final String? avatarUrl;
  final String? avatarInitial;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onStreakTap;

  @override
  Widget build(BuildContext context) {
    return ProfileTitleHeader(
      eyebrow: '$greeting,',
      title: userName,
      scaleTitleToFit: true,
      compactTitle: true,
      streakCount: streakCount,
      avatarUrl: avatarUrl,
      avatarInitial: avatarInitial,
      onAvatarTap: onAvatarTap,
      onStreakTap: onStreakTap,
      action: action,
      accessory: accessory,
    );
  }
}
