import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/dialog_frame_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/custom_text_field.dart';
import 'package:sixam_mart/features/order/controllers/order_controller.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class CancellationDialogueWidget extends StatefulWidget {
  final int? orderId;
  final String? contactNumber;
  final int? reloadOrderId;
  const CancellationDialogueWidget({super.key, required this.orderId, this.contactNumber, this.reloadOrderId});

  @override
  State<CancellationDialogueWidget> createState() => _CancellationDialogueWidgetState();
}

class _CancellationDialogueWidgetState extends State<CancellationDialogueWidget> {

  TextEditingController commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Get.find<OrderController>().getOrderCancelReasons();
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return DialogFrame(
      padding: EdgeInsets.zero,
      child: GetBuilder<OrderController>(builder: (orderController) {
        return Column(mainAxisSize: MainAxisSize.min, children: [

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.divider))),
              child: Text(
                'select_cancellation_reasons'.tr, textAlign: TextAlign.center,
                style: robotoBold.copyWith(color: t.text, fontSize: Dimensions.fontSizeLarge),
              ),
            ),

            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeSmall),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [

                  orderController.orderCancelReasons != null ? orderController.orderCancelReasons!.isNotEmpty ? Flexible(
                    child: ListView.builder(
                      itemCount: orderController.orderCancelReasons!.length,
                      shrinkWrap: true,
                      itemBuilder: (context, index){
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          onTap: (){
                            orderController.setOrderCancelReason(orderController.orderCancelReasons![index].reason);
                          },
                          title: Row(
                            children: [
                              Icon(orderController.orderCancelReasons![index].reason == orderController.cancelReason ? Icons.radio_button_checked : Icons.radio_button_off, color: t.brand, size: 22),
                              const SizedBox(width: Dimensions.paddingSizeSmall),

                              Flexible(child: Text(orderController.orderCancelReasons![index].reason!, style: robotoRegular.copyWith(color: t.text), maxLines: 3, overflow: TextOverflow.ellipsis)),
                            ],
                          ),
                        );
                      },
                    ),
                  ) : const SizedBox() : const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault), child: CircularProgressIndicator())),
                  const SizedBox(height: Dimensions.paddingSizeSmall),

                  Text(
                    'comments'.tr,
                    style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: t.text),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeSmall),

                  CustomTextField(
                    controller: commentController,
                    titleText: 'type_here_your_cancel_reason'.tr,
                    showLabelText: false,
                    maxLines: 2,
                    inputType: TextInputType.multiline,
                    inputAction: TextInputAction.done,
                    capitalization: TextCapitalization.sentences,
                  ),

                ]),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
              child: !orderController.isLoading ? DialogButtons(
                secondaryText: 'cancel'.tr,
                onSecondary: Get.back,
                primaryText: 'submit'.tr,
                onPrimary: () {
                    if((orderController.cancelReason != '' && orderController.cancelReason != null) || commentController.text.isNotEmpty){

                      orderController.cancelOrder(orderID: widget.orderId!, reason: orderController.cancelReason, isParcel: false, comment: commentController.text.trim()).then((success) {
                        if(success){
                          orderController.trackOrder((widget.reloadOrderId ?? widget.orderId).toString(), null, true, contactNumber: widget.contactNumber);
                          // The screen shows another order of the series, so its series list needs the new status too.
                          if(widget.reloadOrderId != null) {
                            orderController.getOrderDetails(widget.reloadOrderId.toString());
                          }
                        }
                      });

                    }else{
                      if(orderController.cancelReason != '' && orderController.cancelReason != null){
                        showCustomSnackBar('you_did_not_select_any_reason'.tr);
                      }else if(commentController.text.isEmpty){
                        showCustomSnackBar('you_did_not_write_any_comment'.tr, getXSnackBar: true);
                      }
                    }
                  },
              ) : const Center(child: CircularProgressIndicator()),
            ),
          ]);
      }),
    );
  }
}

// SUMMARY
// Dialog that asks for a cancel reason or comment and cancels an order, then reloads that order, or the order on
// screen when a different order of its repeat series was canceled.
