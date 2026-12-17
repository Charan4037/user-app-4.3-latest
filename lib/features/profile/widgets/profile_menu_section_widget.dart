import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/profile/domain/constant.dart';
import 'package:sixam_mart/common/widgets/profile_icon_tile_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ProfileMenuSectionWidget extends StatelessWidget {
  final String titleKey;
  final List<ProfileMenuItem> items;

  const ProfileMenuSectionWidget({
    super.key,
    required this.titleKey,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Dimensions.paddingSizeDefault,
        Dimensions.paddingSizeExtraLarge,
        Dimensions.paddingSizeDefault,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
            child: Text(
              titleKey.tr.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                letterSpacing: 0.4,
                color: t.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Material(
            color: t.card,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
              side: BorderSide(color: t.cardBorder),
            ),
            child: Column(
              children: [
                for (int index = 0; index < items.length; index++) ...[
                  _ProfileMenuTile(item: items[index]),
                  if (index != items.length - 1)
                    // Starts after the icon tile so the line only runs under the text.
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 66),
                      child: Container(height: 1, color: t.divider),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final ProfileMenuItem item;
  const _ProfileMenuTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return InkWell(
      onTap: () {
        if (item.onTap != null) {
          item.onTap!();
        } else if (item.route != null && item.route!.isNotEmpty) {
          Get.toNamed(item.route!);
        }
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeSmall,
          ),
          child: Row(
            children: [
              ProfileIconTile(asset: item.iconAsset, icon: item.icon, color: item.color),
              const SizedBox(width: Dimensions.paddingSizeDefault),
              Expanded(
                child: Text(
                  item.titleKey.tr,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: robotoSemiBold.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: item.color ?? t.text,
                  ),
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Icon(Icons.chevron_right, size: 20, color: t.chevron),
            ],
          ),
        ),
      ),
    );
  }
}

// SUMMARY
// Titled card of profile menu rows. A small capital heading sits above an outlined card whose
// rows each show an icon tile, the entry name and a chevron, and open that entry's route or action.
