import 'package:flutter/material.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class RequestedServiceStatusBadge extends StatelessWidget {
  final String? status;
  final String? label;
  const RequestedServiceStatusBadge({super.key, required this.status, required this.label});

  Color get _color {
    switch(status) {
      case 'approved': return const Color(0xFF1FA463);
      case 'rejected': return const Color(0xFFE5484D);
      default: return const Color(0xFFE8920C);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge * 2),
        border: Border.all(color: _color.withValues(alpha: 0.5)),
      ),
      child: Text(label ?? status ?? '', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: _color), maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

// SUMMARY
// Small coloured pill showing a requested service's status: green when approved, red when rejected, amber while pending.
