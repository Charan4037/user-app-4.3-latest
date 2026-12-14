import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class TripDurationStepper extends StatelessWidget {
  final int duration;
  final String? unitLabel;
  final ValueChanged<int> onChanged;
  const TripDurationStepper({super.key, required this.duration, this.unitLabel, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        _StepButton(icon: Icons.remove, onTap: duration > _minDuration ? () => onChanged(duration - 1) : null),

        Expanded(child: Text(
          unitLabel == null ? '$duration' : '$duration ${unitLabel!.tr}',
          textAlign: TextAlign.center,
          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
        )),

        _StepButton(icon: Icons.add, onTap: () => onChanged(duration + 1)),
      ]),
    );
  }

  static const int _minDuration = 1;
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _StepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color color = onTap == null ? Theme.of(context).disabledColor.withValues(alpha: 0.4)
        : Theme.of(context).textTheme.bodyLarge!.color!;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color)),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

// SUMMARY
// The bordered row that counts a number up and down one at a time, shown with the unit it is
// measured in where there is one, and refusing to go below one.
