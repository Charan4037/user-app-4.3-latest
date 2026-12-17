import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/parcel/controllers/parcel_controller.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_text_field.dart';

class DeliveryInstructionBottomSheetWidget extends StatefulWidget {
  const DeliveryInstructionBottomSheetWidget({super.key});

  @override
  State<DeliveryInstructionBottomSheetWidget> createState() => _DeliveryInstructionBottomSheetWidgetState();
}

class _DeliveryInstructionBottomSheetWidgetState extends State<DeliveryInstructionBottomSheetWidget> {

  @override
  void initState() {
    Get.find<ParcelController>().getParcelInstruction();
    Get.find<ParcelController>().setCustomNoteController(Get.find<ParcelController>().customNote ?? '', notify: false);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ParcelController>(builder: (parcelController) {
      return Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8, minHeight: 250, maxWidth: 500),
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        decoration: BoxDecoration(
          color: ProfileTokens.of(context).dialogSurface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(Dimensions.radiusExtraLarge + 4),
            topRight: Radius.circular(Dimensions.radiusExtraLarge + 4),
          ),
        ),
        child: parcelController.parcelInstructionList != null ? SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

            Align(
              alignment: Alignment.center,
              child: Container(
                height: 4, width: 40,
                decoration: BoxDecoration(
                  color: Theme.of(context).disabledColor.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                ),
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            Row(children: [
              Container(
                width: 4, height: 18,
                margin: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
                decoration: BoxDecoration(color: Theme.of(context).primaryColor, borderRadius: BorderRadius.circular(2)),
              ),
              Expanded(child: Text('delivery_instruction'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: ProfileTokens.of(context).text))),
              InkWell(
                onTap: () => Get.back(),
                customBorder: const CircleBorder(),
                child: Container(
                  height: 30, width: 30,
                  decoration: BoxDecoration(color: ProfileTokens.of(context).fieldFill, shape: BoxShape.circle),
                  child: Icon(Icons.close, color: ProfileTokens.of(context).textSecondary, size: 18),
                ),
              ),
            ]),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            parcelController.parcelInstructionList!.isNotEmpty ? Text("choose_delivery_instructions".tr, style: robotoMedium.copyWith(color: ProfileTokens.of(context).textSecondary)) : const SizedBox(),
            const SizedBox(height: Dimensions.paddingSizeSmall + 2),

            parcelController.parcelInstructionList!.isNotEmpty ? ListView.builder(
              itemCount: parcelController.parcelInstructionList!.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                  child: InkWell(
                    onTap: () {
                      parcelController.setInstructionSelectedIndex(index);
                    },
                    child: SelectedCardWidget(title: parcelController.parcelInstructionList![index].instruction!, isSelect: parcelController.instructionSelectedIndex == index),
                  ),
                );
              },
            ) : const SizedBox(),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            Row(
              children: [
                parcelController.parcelInstructionList!.isNotEmpty ? Text("or".tr, style: robotoBold.copyWith(color: ProfileTokens.of(context).text)) : const SizedBox(),
                SizedBox(width: parcelController.parcelInstructionList!.isNotEmpty ? Dimensions.paddingSizeExtraSmall : 0),

                Text("add_custom_note".tr, style: robotoBold.copyWith(color: ProfileTokens.of(context).text)),
              ],
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            CustomTextField(
              titleText: "type_here_your_note".tr,
              showLabelText: false,
              maxLines: 3,
              controller: parcelController.customNoteController,
              onChanged: (value) {
                parcelController.setCustomNoteController(value);
              }
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),

            CustomButton(
              onPressed: (parcelController.instructionSelectedIndex != -1 || parcelController.customNoteController.text.isNotEmpty) ? () {

                parcelController.setSelectedIndex(null);
                parcelController.setCustomNote(null);
                Get.back();

              } : null,
              buttonText: 'apply'.tr,
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),

          ]),
        ) : const Center(child: CircularProgressIndicator()),

      );
    });
  }
}

class SelectedCardWidget extends StatelessWidget {
  final bool isSelect;
  final String title;
  const SelectedCardWidget({super.key, required this.isSelect, required this.title});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens tokens = ProfileTokens.of(context);
    final Color brand = Theme.of(context).primaryColor;

    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: isSelect ? brand.withValues(alpha: tokens.dark ? 0.18 : 0.07) : tokens.fieldFill,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault + 2),
        border: Border.all(color: isSelect ? brand : tokens.cardBorder, width: isSelect ? 1.5 : 1),
      ),
      child: Row(children: [
        Expanded(child: Text(title, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: tokens.text), maxLines: 2, overflow: TextOverflow.ellipsis)),
        const SizedBox(width: Dimensions.paddingSizeDefault),
        Icon(isSelect ? Icons.check_circle_rounded : Icons.radio_button_unchecked, color: isSelect ? brand : tokens.chevron, size: 22),
      ]),
    );
  }
}

// SUMMARY
// Bottom sheet for choosing a parcel delivery instruction from the server list or typing a custom note, with selectable instruction cards and an Apply button.
