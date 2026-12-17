import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/profile_icon_tile_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/address/domain/models/address_model.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddressWidget extends StatelessWidget {
  final AddressModel? address;
  final bool fromAddress;
  final bool fromCheckout;
  final Function? onRemovePressed;
  final Function? onEditPressed;
  final Function? onTap;
  final bool isSelected;
  final bool fromDashBoard;
  const AddressWidget({super.key, required this.address, required this.fromAddress, this.onRemovePressed, this.onEditPressed,
    this.onTap, this.fromCheckout = false, this.isSelected = false, this.fromDashBoard = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool isCard = !fromDashBoard && !fromCheckout;
    final String typeIcon = address!.addressType == 'home' ? Images.homeIcon : address!.addressType == 'office' ? Images.workIcon : Images.otherIcon;

    return CustomInkWell(
      onTap: onTap as void Function()?,
      radius: fromDashBoard ? Dimensions.radiusLarge : fromCheckout ? 0 : Dimensions.radiusLarge,
      child: Padding(
        padding: EdgeInsets.only(bottom: fromCheckout ? 0 : Dimensions.paddingSizeSmall),
        child: Container(
          decoration: fromDashBoard ? BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            border: Border.all(color: isSelected ? Theme.of(context).primaryColor : Colors.transparent, width: isSelected ? 1 : 0),
          ) : fromCheckout ? const BoxDecoration() : t.cardDecoration(
            borderColor: isSelected ? t.brand : null, borderWidth: isSelected ? 1.5 : 1,
          ),
          child: Padding(
            padding: EdgeInsets.all(ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeDefault : Dimensions.paddingSizeSmall),
            child: Row(mainAxisAlignment: MainAxisAlignment.start,
              children: [
                if(isCard) ...[
                  ProfileIconTile(asset: typeIcon, size: 44),
                  const SizedBox(width: Dimensions.paddingSizeDefault),
                ],

                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if(isCard) Text(address!.addressType!.tr, style: robotoSemiBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text), maxLines: 1, overflow: TextOverflow.ellipsis)
                    else Row(mainAxisSize: MainAxisSize.min, children: [
                      Image.asset(
                        typeIcon, color: Theme.of(context).primaryColor,
                        height: ResponsiveHelper.isDesktop(context) ? 25 : 20, width: ResponsiveHelper.isDesktop(context) ? 25 : 20,
                      ),
                      const SizedBox(width: Dimensions.paddingSizeSmall),

                      Text(address!.addressType!.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault)),
                    ]),
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                    Text(
                      address!.address!,
                      style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: isCard ? t.textMuted : Theme.of(context).disabledColor),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                  ]),
                ),

                if(fromAddress) ...[
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  _ActionButton(icon: Icons.edit_outlined, color: Colors.blueGrey, onTap: onEditPressed as void Function()?),
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  _ActionButton(icon: Icons.delete_outline, color: Theme.of(context).colorScheme.error, onTap: onRemovePressed as void Function()?),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _ActionButton({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      child: ProfileIconTile(icon: icon, color: color, size: 40),
    );
  }
}

// SUMMARY
// Saved address row. In the address list it is an outlined card with a type icon, the address and edit and
// delete buttons; at checkout and in the address sheet it stays a plain selectable row.
