import 'package:flutter/material.dart';
import 'package:sixam_mart/util/dimensions.dart';

class BrandAddButton extends StatelessWidget {
  final bool isAdding;
  const BrandAddButton({super.key, required this.isAdding});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34, height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: isAdding
          ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : const Icon(Icons.add, size: 22, color: Colors.white),
    );
  }
}

// SUMMARY
// Brand-coloured square "+" button shown on product and dish cards before an item is in the cart, with a spinner while the add is in flight.
