import 'package:flutter/material.dart';
import 'package:sixam_mart/common/widgets/profile_icon_tile_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class SupportButtonWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? info;
  final Color color;
  final Function onTap;
  const SupportButtonWidget({super.key, required this.icon, required this.title, required this.info, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return InkWell(
      onTap: onTap as void Function()?,
      borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      child: Container(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        decoration: t.cardDecoration(),
        child: Row(children: [
          ProfileIconTile(icon: icon, color: color, size: 44),
          const SizedBox(width: Dimensions.paddingSizeDefault),

          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text)),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Text(info ?? '', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: color), maxLines: 2, overflow: TextOverflow.ellipsis),
          ])),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          Icon(Icons.chevron_right, color: t.chevron),
        ]),
      ),
    );
  }
}

// SUMMARY
// Outlined contact card used on the Help & Support page. Shows a coloured icon tile, a bold title and the contact detail in colour,
// and runs the given action when tapped.
