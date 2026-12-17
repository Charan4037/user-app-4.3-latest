import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class CustomDropdownButton extends StatefulWidget {
  final List<String>? items;
  final bool showTitle;
  final bool isBorder;
  final String? hintText;
  final double? borderRadius;
  final Color? backgroundColor;
  final Function(String?)? onChanged;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final FontWeight? titleFontWeight;
  final String? selectedValue;
  final List<DropdownMenuItem<String>>? dropdownMenuItems;
  final Widget? iconWidget;
  final double arrowRightPadding;

  const CustomDropdownButton({
    super.key,
    this.items,
    this.showTitle = true,
    this.isBorder = true,
    this.hintText,
    this.borderRadius,
    this.backgroundColor,
    this.onChanged,
    this.validator,
    this.onSaved,
    this.titleFontWeight,
    this.selectedValue,
    this.dropdownMenuItems,
    this.iconWidget,
    this.arrowRightPadding = 8,
  });

  @override
  State<CustomDropdownButton> createState() => _CustomDropdownButtonState();
}

class _CustomDropdownButtonState extends State<CustomDropdownButton> {
  late final ValueNotifier<String?> _selectedValue = ValueNotifier(widget.selectedValue);

  @override
  void didUpdateWidget(CustomDropdownButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedValue != widget.selectedValue) {
      _selectedValue.value = widget.selectedValue;
    }
  }

  @override
  void dispose() {
    _selectedValue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? t.fieldFill,
        borderRadius: BorderRadius.circular(widget.borderRadius ?? Dimensions.radiusLarge),
      ),
      child: DropdownButtonFormField2<String>(

        isExpanded: true,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
          focusedBorder: _border(t.brand, 1.6),
          enabledBorder: _border(t.fieldBorder, 1.2),
          disabledBorder: _border(t.fieldBorder, 1.2),
          focusedErrorBorder: _border(Theme.of(context).colorScheme.error, 1.6),
          errorBorder: _border(Theme.of(context).colorScheme.error, 1.2),
        ),
        hint: Text(
          widget.hintText ?? 'select_an_option'.tr,
          style: robotoRegular.copyWith(color: Colors.grey),
        ),
        valueListenable: _selectedValue,
        items: (widget.dropdownMenuItems?.map((item) => DropdownItem<String>(
          value: item.value,
          enabled: item.enabled,
          onTap: item.onTap,
          child: item.child,
        )).toList() ?? widget.items?.map((item) => DropdownItem<String>(
          value: item,
          child: Text(
            item, style: robotoRegular,
          ),
        )).toList()) ?? [
          DropdownItem<String>(
            value: null,
            child: Text(
              'no_data_available'.tr,
              style: robotoRegular.copyWith(color: Colors.grey),
            ),
          )
        ],
        validator: widget.validator ?? (value) {
          if (value == null) {
            return 'please_select_an_option'.tr;
          }
          return null;
        },
        onChanged: widget.onChanged == null ? null : (value) {
          _selectedValue.value = value;
          widget.onChanged!(value);
        },
        onSaved: widget.onSaved,
        buttonStyleData: FormFieldButtonStyleData(
          padding: EdgeInsets.only(right: widget.arrowRightPadding),
        ),
        iconStyleData: IconStyleData(
          icon: widget.iconWidget ?? Icon(Icons.keyboard_arrow_down, color: Theme.of(context).disabledColor, size: 28),
        ),
        dropdownStyleData: DropdownStyleData(
          maxHeight: 300,
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            border: Border.all(color: t.cardBorder),
          ),
        ),
        menuItemStyleData: const MenuItemStyleData(
          padding: EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
    );
  }

  OutlineInputBorder _border(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(widget.borderRadius ?? Dimensions.radiusLarge)),
      borderSide: widget.isBorder ? BorderSide(width: width, color: color) : BorderSide.none,
    );
  }
}

// SUMMARY
// Shared form dropdown with a hint, validator and themed border. Shows either plain string items
// or caller-built menu items, and keeps the selected value in sync with the parent.
