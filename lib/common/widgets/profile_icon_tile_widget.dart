import 'package:flutter/material.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';

class ProfileIconTile extends StatelessWidget {
  final String? asset;
  final IconData? icon;
  final Color? color;
  final double size;
  const ProfileIconTile({super.key, this.asset, this.icon, this.color, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color accent = color ?? t.brand;
    final double iconSize = size * 0.52;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: t.dark ? 0.16 : 0.1),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: accent.withValues(alpha: t.dark ? 0.4 : 0.25), width: 1.5),
      ),
      child: icon != null
          ? Icon(icon, size: iconSize, color: accent)
          : Image.asset(asset!, width: iconSize, height: iconSize, fit: BoxFit.contain, color: accent),
    );
  }
}

// SUMMARY
// Small rounded tile with an outlined tint and a single icon inside, used at the start of profile
// rows and stat tiles. Takes an image asset or a built-in icon, in the brand green or a given colour.
