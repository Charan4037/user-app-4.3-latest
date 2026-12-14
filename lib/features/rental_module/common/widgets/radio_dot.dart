import 'package:flutter/material.dart';

class RadioDot extends StatelessWidget {
  final bool isSelected;
  final Color? color;
  const RadioDot({super.key, required this.isSelected, this.color});

  @override
  Widget build(BuildContext context) {
    final Color selectedColor = color ?? Theme.of(context).primaryColor;

    return Container(
      height: 22, width: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? selectedColor : Theme.of(context).disabledColor.withValues(alpha: 0.4),
          width: 2,
        ),
      ),
      child: isSelected ? Center(child: Container(
        height: 12, width: 12,
        decoration: BoxDecoration(shape: BoxShape.circle, color: selectedColor),
      )) : null,
    );
  }
}

// SUMMARY
// The filled ring used to mark the chosen row in the rental module's pick-one lists.
