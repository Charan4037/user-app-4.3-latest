import 'package:flutter/cupertino.dart';
import 'package:sixam_mart/common/widgets/profile_icon_tile_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:flutter/material.dart';

class ProfileButtonWidget extends StatelessWidget {
  final IconData? icon;
  final String title;
  final bool? isButtonActive;
  final Function onTap;
  final Color? color;
  final String? iconImage;
  final String? languageName;
  const ProfileButtonWidget({super.key, this.icon, required this.title, required this.onTap, this.isButtonActive, this.color, this.iconImage, this.languageName});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Material(
      color: t.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
        side: BorderSide(color: t.cardBorder),
      ),
      child: InkWell(
        onTap: onTap as void Function()?,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
            child: Row(children: [
              ProfileIconTile(asset: iconImage, icon: icon, color: color),
              const SizedBox(width: Dimensions.paddingSizeDefault),

              Expanded(child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoSemiBold.copyWith(color: color ?? t.text))),

              if (isButtonActive != null) Transform.scale(
                scale: 0.8,
                child: CupertinoSwitch(
                  value: isButtonActive!,
                  activeTrackColor: t.brand,
                  onChanged: (bool? value) => onTap(),
                  inactiveTrackColor: t.switchOff,
                ),
              ) else if (languageName != null) Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                      border: Border.all(color: t.cardBorder, width: 1.5),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeExtraSmall),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(languageName!, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(
                            fontSize: Dimensions.fontSizeSmall, color: t.text,
                          )),
                        ),
                        const SizedBox(width: Dimensions.paddingSizeSmall),

                        Icon(Icons.keyboard_arrow_down, size: 16, color: t.chevron),
                      ],
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// SUMMARY
// Settings row used on the settings and edit profile screens. Shows an icon tile and a title,
// with an on/off switch or the current language chip on the right, and runs its action when tapped.
