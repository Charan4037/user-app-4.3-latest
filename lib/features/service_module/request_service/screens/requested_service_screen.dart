import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/common/widgets/no_data_screen.dart';
import 'package:sixam_mart/common/widgets/not_logged_in_screen.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/service_module/request_service/controllers/requested_service_controller.dart';
import 'package:sixam_mart/features/service_module/request_service/widgets/requested_service_details_sheet.dart';
import 'package:sixam_mart/features/service_module/request_service/widgets/requested_service_item_card.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';

class RequestedServiceScreen extends StatefulWidget {
  const RequestedServiceScreen({super.key});

  @override
  State<RequestedServiceScreen> createState() => _RequestedServiceScreenState();
}

class _RequestedServiceScreenState extends State<RequestedServiceScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    if(AuthHelper.isLoggedIn()) {
      Get.find<RequestedServiceController>().getRequestedServices();
    }
    _scrollController.addListener(() {
      if(_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        Get.find<RequestedServiceController>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBar(title: 'requested_service'.tr, backgroundColor: t.card),
      body: !AuthHelper.isLoggedIn() ? NotLoggedInScreen(callBack: (_) => Get.find<RequestedServiceController>().getRequestedServices()) : GetBuilder<RequestedServiceController>(builder: (controller) {
        final services = controller.requestedServices;
        if(services == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if(services.isEmpty) {
          return RefreshIndicator(
            onRefresh: controller.getRequestedServices,
            child: NoDataScreen(text: 'no_data_found'.tr),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.getRequestedServices,
          child: ListView.separated(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            itemCount: services.length + (controller.isLoadingMore ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: Dimensions.paddingSizeSmall),
            itemBuilder: (context, index) {
              if(index == services.length) {
                return const Center(child: Padding(padding: EdgeInsets.all(Dimensions.paddingSizeDefault), child: CircularProgressIndicator()));
              }
              return RequestedServiceItemCard(service: services[index], onTap: () => RequestedServiceDetailsSheet.show(services[index]));
            },
          ),
        );
      }),
    );
  }
}

// SUMMARY
// Profile page listing the services the customer has requested, with a status pill on each, pull to refresh and
// loading of more as they scroll. Tapping one opens its full details; signed-out visitors are asked to sign in.
