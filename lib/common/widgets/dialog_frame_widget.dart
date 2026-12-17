import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class DialogFrame extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsets padding;
  const DialogFrame({
    super.key, required this.child, this.maxWidth = 440,
    this.padding = const EdgeInsets.all(Dimensions.paddingSizeLarge),
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Dialog(
      backgroundColor: t.dialogSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge * 1.2),
        side: BorderSide(color: t.dialogBorder),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraLarge, vertical: Dimensions.paddingSizeExtraLarge),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: PointerInterceptor(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SingleChildScrollView(padding: padding, child: child),
        ),
      ),
    );
  }
}

class DialogBadge extends StatelessWidget {
  final String? asset;
  final IconData? icon;
  final Color? color;
  const DialogBadge({super.key, this.asset, this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color accent = color ?? t.brand;

    return Container(
      width: 72, height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: accent.withValues(alpha: t.dark ? 0.2 : 0.12)),
      child: icon != null ? Icon(icon, size: 34, color: accent) : Image.asset(asset!, width: 34, height: 34, color: accent),
    );
  }
}

class DialogButtons extends StatelessWidget {
  final String primaryText;
  final VoidCallback? onPrimary;
  final String? secondaryText;
  final VoidCallback? onSecondary;
  final Color? primaryColor;
  const DialogButtons({super.key, required this.primaryText, required this.onPrimary, this.secondaryText, this.onSecondary, this.primaryColor});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Row(children: [
      if(secondaryText != null) ...[
        Expanded(child: OutlinedButton(
          onPressed: onSecondary,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48), shape: const StadiumBorder(),
            side: BorderSide(color: t.dialogBorder, width: 1.5), padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
          ),
          child: Text(secondaryText!, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text)),
        )),
        const SizedBox(width: Dimensions.paddingSizeDefault),
      ],

      Expanded(child: ElevatedButton(
        onPressed: onPrimary,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, 48), shape: const StadiumBorder(), elevation: 0,
          backgroundColor: primaryColor ?? t.brand, foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
        ),
        child: Text(primaryText, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.white)),
      )),
    ]);
  }
}

// SUMMARY
// Shared building blocks for dialogs: a rounded, outlined frame that scrolls if the content is tall, a round icon
// badge, and a pair of pill buttons (outlined secondary, filled primary), so every dialog looks the same.
