import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class TripPaymentLine extends StatelessWidget {
  final String label;
  final String icon;
  final String method;
  final double amount;
  final Widget? trailing;
  final Widget? tag;
  final Widget? amountTag;
  const TripPaymentLine({
    super.key, required this.label, required this.icon, required this.method,
    required this.amount, this.trailing, this.tag, this.amountTag,
  });

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(label, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),

          if(tag != null) ...[
            const SizedBox(width: Dimensions.paddingSizeSmall),
            tag!,
          ],
        ]),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),

        Row(children: [
          // The icons are drawn at their own proportions, so the wider money one sits centred in the same square.
          SizedBox(width: 16, height: 16, child: Center(child: SvgPicture.asset(icon, width: 16))),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          Flexible(child: RichText(
            maxLines: 1, overflow: TextOverflow.ellipsis,
            text: TextSpan(children: [
              TextSpan(text: '$method – ', style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyLarge?.color,
              )),
              TextSpan(text: PriceConverter.convertPrice(amount), style: robotoBold.copyWith(
                fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyLarge?.color,
              )),
            ]),
          )),

          if(amountTag != null) ...[
            const SizedBox(width: Dimensions.paddingSizeSmall),
            amountTag!,
          ],
        ]),
      ])),

      ?trailing,
    ]);
  }
}

// SUMMARY
// One line of a rental trip's payment info: what is being paid for, the method it is paid through
// and the amount, with a tag for where that payment has got to and room beside it for whatever the
// customer can still do about it.
