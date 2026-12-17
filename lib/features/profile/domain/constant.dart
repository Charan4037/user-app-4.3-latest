import 'package:flutter/material.dart';

class ProfileMenuItem {
  final String titleKey;
  final String? iconAsset;
  final IconData? icon;
  final String? route;
  final VoidCallback? onTap;
  final Color? color;

  const ProfileMenuItem({
    required this.titleKey,
    this.iconAsset,
    this.icon,
    this.route,
    this.onTap,
    this.color,
  });
}
