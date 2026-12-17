import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/service_module/request_service/domain/models/requested_service_model.dart';
import 'package:sixam_mart/features/service_module/request_service/widgets/requested_service_status_badge.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class RequestedServiceDetailsSheet extends StatelessWidget {
  final RequestedServiceModel service;
  const RequestedServiceDetailsSheet({super.key, required this.service});

  static void show(RequestedServiceModel service) {
    Get.bottomSheet(RequestedServiceDetailsSheet(service: service), isScrollControlled: true, backgroundColor: Colors.transparent);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      constraints: BoxConstraints(maxHeight: context.height * 0.85),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge * 1.2)),
        border: Border.all(color: t.cardBorder),
      ),
      child: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

          Center(child: Container(
            height: 4, width: 40,
            decoration: BoxDecoration(color: t.divider, borderRadius: BorderRadius.circular(4)),
          )),
          const SizedBox(height: Dimensions.paddingSizeLarge),

          Row(children: [
            Expanded(child: Text(service.serviceName ?? '', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: t.text))),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            RequestedServiceStatusBadge(status: service.status, label: service.statusLabel),
          ]),
          const SizedBox(height: Dimensions.paddingSizeLarge),

          if(service.categoryName != null) _row(t, 'category'.tr, service.categoryName!),
          if(service.createdAt != null) _row(t, 'date'.tr, DateConverter.dateTimeStringToDateTime(service.createdAt!)),
          if(service.description != null && service.description!.isNotEmpty) _row(t, 'description'.tr, service.description!),
          if(service.feedback != null && service.feedback!.isNotEmpty) _row(t, 'feedback'.tr, service.feedback!),
        ]),
      )),
    );
  }

  Widget _row(ProfileTokens t, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textMuted)),
        const SizedBox(height: 4),

        Text(value, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text)),
      ]),
    );
  }
}

// SUMMARY
// Bottom sheet with the full detail of one requested service: name, status, category, date requested, the
// customer's description and any feedback from the platform.
