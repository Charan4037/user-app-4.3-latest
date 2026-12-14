import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/custom_text_field.dart';
import 'package:sixam_mart/features/rental_module/rental_order/controllers/taxi_order_controller.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class BookingCancelBottomSheet extends StatefulWidget {
  final int tripId;
  final VoidCallback onCancelled;
  const BookingCancelBottomSheet({super.key, required this.tripId, required this.onCancelled});

  @override
  State<BookingCancelBottomSheet> createState() => _BookingCancelBottomSheetState();
}

class _BookingCancelBottomSheetState extends State<BookingCancelBottomSheet> {
  // The most the platform keeps of a cancellation note.
  static const int _maxNoteLength = 1000;

  final TextEditingController _noteController = TextEditingController();
  String? _reason;

  @override
  void initState() {
    super.initState();
    Get.find<TaxiOrderController>().getCancellationReasons();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit(TaxiOrderController taxiOrderController) async {
    if(_reason == null) {
      showCustomSnackBar('you_did_not_select_any_reason'.tr);
      return;
    }
    final String note = _noteController.text.trim();
    final bool cancelled = await taxiOrderController.cancelTrip(
      id: widget.tripId, reason: _reason, note: note.length > _maxNoteLength ? note.substring(0, _maxNoteLength) : note,
    );
    if(cancelled) {
      // A trip_status push may have closed this sheet already; popping again would take the page under it.
      if(mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        Get.back();
      }
      widget.onCancelled();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: context.height * 0.8),
      // The sheet is lifted by the keyboard, so the comment stays in view while it is typed.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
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
              child: Text('select_cancellation_reasons'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            ),

            GetBuilder<TaxiOrderController>(builder: (taxiOrderController) {
              final List<String>? reasons = taxiOrderController.cancellationReasons;
              if(reasons == null) {
                return const Center(child: Padding(
                  padding: EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault), child: CircularProgressIndicator(),
                ));
              }
              if(reasons.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                  child: Text('no_reasons_available'.tr, style: robotoRegular.copyWith(color: Theme.of(context).disabledColor)),
                );
              }
              return Column(children: reasons.map((String reason) => InkWell(
                onTap: () => setState(() => _reason = reason),
                child: Row(children: [
                  Expanded(child: Text(reason, style: robotoRegular, maxLines: 3, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                  Checkbox(
                    value: reason == _reason,
                    activeColor: Theme.of(context).primaryColor,
                    onChanged: (_) => setState(() => _reason = reason),
                  ),
                ]),
              )).toList());
            }),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            Text('comments'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            CustomTextField(
              controller: _noteController,
              titleText: 'type_here_your_cancel_reason'.tr,
              showLabelText: false,
              maxLines: 2,
              inputType: TextInputType.multiline,
              inputAction: TextInputAction.done,
              capitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
          ]),
        )),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeSmall),
          child: SafeArea(child: GetBuilder<TaxiOrderController>(builder: (taxiOrderController) {
            // Nothing can be cancelled without a reason from the platform's own list.
            final bool canSubmit = (taxiOrderController.cancellationReasons ?? []).isNotEmpty;

            return !taxiOrderController.isLoading ? Row(children: [
              Expanded(child: CustomButton(
                buttonText: 'cancel'.tr, color: Theme.of(context).disabledColor,
                onPressed: () => Get.back(),
              )),
              const SizedBox(width: Dimensions.paddingSizeSmall),

              Expanded(child: CustomButton(
                buttonText: 'submit'.tr,
                onPressed: canSubmit ? () => _submit(taxiOrderController) : null,
              )),
            ]) : const Center(child: CircularProgressIndicator());
          })),
        ),
      ]),
    );
  }
}

// SUMMARY
// The sheet that cancels a pending rental trip, laid out like the app's other cancellation sheets: the reasons the
// platform allows, a comment, and Cancel and Submit buttons. The trip is only cancelled once a reason is chosen, and
// the caller is told when it is.
