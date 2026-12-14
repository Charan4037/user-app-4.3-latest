part of '../rental_checkout_screen.dart';

class _CheckoutCard extends StatelessWidget {
  const _CheckoutCard({required this.title, required this.child, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),

            if(subtitle != null) ...[
              const SizedBox(height: 2),
              Text(subtitle!, style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor,
              )),
            ],
          ])),
        ]),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        child,
      ]),
    );
  }
}

class _CheckoutCustomerInfo extends StatelessWidget {
  const _CheckoutCustomerInfo({
    required this.nameController, required this.phoneController, required this.emailController,
    required this.nameNode, required this.phoneNode, required this.emailNode,
    required this.onCountryChanged, required this.isSelfDrive, required this.receiver, required this.onEditReceiver,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final FocusNode nameNode;
  final FocusNode phoneNode;
  final FocusNode emailNode;
  final ValueChanged<CountryCode> onCountryChanged;
  final bool isSelfDrive;
  final ReceiverInfo? receiver;
  final VoidCallback onEditReceiver;

  @override
  Widget build(BuildContext context) {
    // A guest has nothing on file, so the card asks for it instead of showing it.
    if(AuthHelper.isGuestLoggedIn()) {
      return _CheckoutCard(title: 'customer_information'.tr, child: Column(children: [
        CustomTextField(
          labelText: 'contact_person_name'.tr, titleText: 'write_name'.tr,
          inputType: TextInputType.name, controller: nameController, focusNode: nameNode,
          nextFocus: phoneNode, capitalization: TextCapitalization.words, required: true,
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        CustomTextField(
          labelText: 'contact_person_number'.tr, titleText: 'write_number'.tr,
          controller: phoneController, focusNode: phoneNode, nextFocus: emailNode,
          inputType: TextInputType.phone, isPhone: true, required: true,
          onCountryChanged: onCountryChanged,
          countryDialCode: CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).code
              ?? Get.find<LocalizationController>().locale.countryCode,
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        CustomTextField(
          titleText: 'enter_email'.tr, labelText: 'email'.tr,
          controller: emailController, focusNode: emailNode,
          inputAction: TextInputAction.done, inputType: TextInputType.emailAddress,
          prefixIcon: Icons.mail, required: true,
        ),
      ]));
    }

    return _CheckoutCard(title: 'customer_information'.tr, child: Column(children: [
      Row(children: [
        Container(
          height: 36, width: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(Icons.person_outline, size: 20, color: Theme.of(context).disabledColor),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        // Once a receiver is named, the trip is theirs and the card shows them instead of the account.
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if((receiver?.name ?? nameController.text).isNotEmpty) ...[
            Text(
              receiver?.name ?? nameController.text,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
            ),
            const SizedBox(height: 2),
          ],

          for(final String detail in [receiver?.phone ?? phoneController.text, receiver?.email ?? ''].where((String text) => text.isNotEmpty))
            Text(
              detail,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor),
            ),
        ])),

        CustomInkWell(
          onTap: onEditReceiver,
          radius: Dimensions.radiusSmall,
          padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
          child: const Icon(Icons.mode_edit_outline_outlined, size: 24, color: Colors.blue),
        ),
      ]),

      // Documents are only ever asked for on a trip the customer drives themselves.
      if(isSelfDrive) ...[
        const SizedBox(height: Dimensions.paddingSizeDefault),
        const _NecessaryDocumentRow(),
      ],
    ]));
  }
}

class _NecessaryDocumentRow extends StatelessWidget {
  const _NecessaryDocumentRow();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NecessaryDocumentController>(builder: (NecessaryDocumentController documentController) {
      final NecessaryDocumentModel? document = documentController.document;
      final bool uploaded = (document?.documents.isNotEmpty ?? false);
      // Documents on file that the platform would still refuse; no answer yet is not a refusal.
      final bool needsAttention = uploaded && !(document?.ready ?? true);
      final Color error = Theme.of(context).colorScheme.error;

      return CustomInkWell(
        // Nothing on file yet means there is no list worth showing — go straight to adding one.
        onTap: () async {
          await (uploaded
              ? Get.to(() => const NecessaryDocumentScreen())
              : Get.to(() => const EditNecessaryDocumentScreen()));
          documentController.getNecessaryDocument();
        },
        radius: Dimensions.radiusDefault,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          decoration: BoxDecoration(
            color: needsAttention ? error.withValues(alpha: 0.06) : Theme.of(context).disabledColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            border: needsAttention ? Border.all(color: error.withValues(alpha: 0.3)) : null,
          ),
          child: needsAttention ? Row(children: [
            Icon(Icons.error_outline, size: 22, color: error),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                _attentionText(document!), maxLines: 2, overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: error),
              ),
              Text('tap_to_update'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.blue)),
            ])),
          ]) : uploaded ? Row(children: [
            Icon(Icons.description_outlined, size: 22, color: Theme.of(context).primaryColor),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            Expanded(child: RichText(
              maxLines: 1, overflow: TextOverflow.ellipsis,
              text: TextSpan(children: [
                TextSpan(text: '${'documents_uploaded'.tr} ', style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyLarge?.color,
                )),
                TextSpan(text: 'tap_to_view'.tr, style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeDefault, color: Colors.blue,
                )),
              ]),
            )),

            if(document?.hasExpired ?? false) ...[
              const SizedBox(width: Dimensions.paddingSizeSmall),
              const ExpiredDocumentBadge(),
            ],
          ]) : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.add_circle_outline, size: 22, color: Theme.of(context).textTheme.bodyLarge?.color),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            Text('add_necessary_document'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
          ]),
        ),
      );
    });
  }

  String _attentionText(NecessaryDocumentModel document) {
    if(document.issues.isEmpty) {
      return 'documents_need_attention'.tr;
    }
    return document.issues.map((issue) =>
        '${issue.slot == 'driving_license' ? 'driving_license' : 'identity_document'}_${issue.expired ? 'expired' : 'missing'}'.tr).join(', ');
  }
}

// SUMMARY
// The card shell the rental checkout sections share, and the customer information card inside it —
// the signed-in customer's name and number, or the fields a guest fills in instead — with the self driven
// documents row, which says whether the documents on file are in need of replacing.
