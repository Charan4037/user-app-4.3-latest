import 'package:flutter/material.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/service_module/request_service/domain/models/requested_service_model.dart';
import 'package:sixam_mart/features/service_module/request_service/widgets/requested_service_status_badge.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class RequestedServiceItemCard extends StatelessWidget {
  final RequestedServiceModel service;
  final VoidCallback onTap;
  const RequestedServiceItemCard({super.key, required this.service, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      child: Container(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        decoration: t.cardDecoration(),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            child: CustomImage(image: service.categoryImageFullUrl ?? '', height: 56, width: 56),
          ),
          const SizedBox(width: Dimensions.paddingSizeDefault),

          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(
                service.serviceName ?? '',
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text), maxLines: 2, overflow: TextOverflow.ellipsis,
              )),
              const SizedBox(width: Dimensions.paddingSizeSmall),

              RequestedServiceStatusBadge(status: service.status, label: service.statusLabel),
            ]),

            if(service.categoryName != null) ...[
              const SizedBox(height: 4),
              Text(service.categoryName!, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],

            if(service.createdAt != null) ...[
              const SizedBox(height: 4),
              Text(
                DateConverter.dateTimeStringToDateTime(service.createdAt!),
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textMuted),
              ),
            ],
          ])),
        ]),
      ),
    );
  }
}

// SUMMARY
// One requested service in the list: its category picture, name, status pill, category and the date it was requested.
// Opens the details sheet when tapped.
