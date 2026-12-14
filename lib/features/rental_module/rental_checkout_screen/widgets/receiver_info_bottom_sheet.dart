import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/custom_text_field.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/domain/models/receiver_info.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/custom_validator.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ReceiverInfoBottomSheet extends StatefulWidget {
  // What the account itself holds, so a sheet saved without a change books no receiver at all.
  final ReceiverInfo account;
  final ReceiverInfo? current;
  final ValueChanged<ReceiverInfo?> onSaved;
  const ReceiverInfoBottomSheet({super.key, required this.account, required this.current, required this.onSaved});

  @override
  State<ReceiverInfoBottomSheet> createState() => _ReceiverInfoBottomSheetState();
}

class _ReceiverInfoBottomSheetState extends State<ReceiverInfoBottomSheet> {
  // The most the server keeps of a receiver's name.
  static const int _maxNameLength = 255;

  late final ReceiverInfo _shown = widget.current ?? widget.account;
  late final TextEditingController _nameController = TextEditingController(text: _shown.name);
  late final TextEditingController _phoneController = TextEditingController(text: _shown.phone);
  late final TextEditingController _emailController = TextEditingController(text: _shown.email);
  final FocusNode _nameNode = FocusNode();
  final FocusNode _phoneNode = FocusNode();
  final FocusNode _emailNode = FocusNode();

  String? _dialCode = CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).dialCode
      ?? Get.find<LocalizationController>().locale.countryCode;
  bool _isPhoneLoading = true;

  @override
  void initState() {
    super.initState();
    _splitPhone();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _nameNode.dispose();
    _phoneNode.dispose();
    _emailNode.dispose();
    super.dispose();
  }

  // The number is held whole, with its dial code; the field wants the code and the rest apart.
  Future<void> _splitPhone() async {
    final String phone = _phoneController.text.trim();
    if(phone.isNotEmpty) {
      final PhoneValid parsed = await CustomValidator.isPhoneValid(phone);
      if(parsed.isValid) {
        _phoneController.text = parsed.phone.replaceFirst('+${parsed.countryCode}', '');
        _dialCode = '+${parsed.countryCode}';
      }
    }
    if(mounted) {
      setState(() => _isPhoneLoading = false);
    }
  }

  Future<void> _save() async {
    final String name = _nameController.text.trim();
    final String email = _emailController.text.trim();
    final String number = _phoneController.text.trim();

    if(email.isNotEmpty && !CustomValidator.isEmailValid(email)) {
      showCustomSnackBar('enter_a_valid_email_address'.tr);
      return;
    }

    String phone = '';
    if(number.isNotEmpty) {
      final PhoneValid parsed = await CustomValidator.isPhoneValid('$_dialCode$number');
      if(!parsed.isValid) {
        showCustomSnackBar('invalid_phone_number'.tr);
        return;
      }
      phone = parsed.phone;
    }

    final ReceiverInfo receiver = ReceiverInfo(
      name: name.length > _maxNameLength ? name.substring(0, _maxNameLength) : name, phone: phone, email: email,
    );
    Get.back();
    widget.onSaved(receiver.isEmpty || receiver.sameAs(widget.account) ? null : receiver);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: context.height * 0.9),
      // The sheet is lifted by the keyboard, so the field being typed in stays in view.
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [

        Center(child: Container(
          height: 5, width: 40,
          margin: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
            color: Theme.of(context).disabledColor.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          ),
        )),

        Flexible(child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

            Padding(
              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
              child: Text('receiver_information'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            CustomTextField(
              labelText: 'contact_person_name'.tr, titleText: 'write_name'.tr,
              inputType: TextInputType.name, controller: _nameController, focusNode: _nameNode,
              nextFocus: _phoneNode, capitalization: TextCapitalization.words,
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),

            _isPhoneLoading
                ? const Center(child: Padding(padding: EdgeInsets.all(Dimensions.paddingSizeDefault), child: CircularProgressIndicator()))
                : CustomTextField(
                    labelText: 'contact_person_number'.tr, titleText: 'write_number'.tr,
                    controller: _phoneController, focusNode: _phoneNode, nextFocus: _emailNode,
                    inputType: TextInputType.phone, isPhone: true,
                    onCountryChanged: (CountryCode countryCode) => _dialCode = countryCode.dialCode,
                    countryDialCode: _dialCode,
                  ),
            const SizedBox(height: Dimensions.paddingSizeLarge),

            CustomTextField(
              titleText: 'enter_email'.tr, labelText: 'email'.tr,
              controller: _emailController, focusNode: _emailNode,
              inputAction: TextInputAction.done, inputType: TextInputType.emailAddress,
              prefixIcon: Icons.mail,
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
          ]),
        )),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeSmall),
          child: SafeArea(child: Row(children: [
            Expanded(child: CustomButton(
              buttonText: 'cancel'.tr, color: Theme.of(context).disabledColor,
              onPressed: () => Get.back(),
            )),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            Expanded(child: CustomButton(buttonText: 'save'.tr, onPressed: _save)),
          ])),
        ),
      ]),
    );
  }
}

// SUMMARY
// The sheet that opens from the checkout's customer information, where a signed-in customer names who will receive the
// trip: a name, phone and email, each optional. Saving what the account already holds clears the receiver.
