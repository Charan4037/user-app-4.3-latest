import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/rental_module/rental_order/controllers/taxi_order_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/cancel_payment_dialog_widget.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class TaxiPaymentScreen extends StatefulWidget {
  final String? paymentUrl;
  final int orderId;
  final bool isDeposit;
  const TaxiPaymentScreen({super.key, required this.paymentUrl, required this.orderId, this.isDeposit = false});

  @override
  TaxiPaymentScreenState createState() => TaxiPaymentScreenState();
}

class TaxiPaymentScreenState extends State<TaxiPaymentScreen> {
  late String selectedUrl;
  double value = 0.0;
  final bool _isLoading = true;
  PullToRefreshController? pullToRefreshController;
  late MyInAppBrowser browser;

  @override
  void initState() {
    super.initState();

    selectedUrl = widget.paymentUrl??'';
    if (kDebugMode) {
      debugPrint('==========url=======> $selectedUrl');
    }

    _initData();
  }

  void _initData() async {

    browser = MyInAppBrowser(orderID: widget.orderId, guestId: '2334', isDeposit: widget.isDeposit);

    if(GetPlatform.isAndroid){
      await InAppWebViewController.setWebContentsDebuggingEnabled(kDebugMode);

      bool swAvailable = await WebViewFeature.isFeatureSupported(WebViewFeature.SERVICE_WORKER_BASIC_USAGE);
      bool swInterceptAvailable = await WebViewFeature.isFeatureSupported(WebViewFeature.SERVICE_WORKER_SHOULD_INTERCEPT_REQUEST);

      if (swAvailable && swInterceptAvailable) {
        ServiceWorkerController serviceWorkerController = ServiceWorkerController.instance();
        await serviceWorkerController.setServiceWorkerClient(ServiceWorkerClient(
          shouldInterceptRequest: (request) async {
            if (kDebugMode) {
              debugPrint('$request');
            }
            return null;
          },
        ));
      }
    }

    await browser.openUrlRequest(
      urlRequest: URLRequest(url: WebUri(selectedUrl)),
      settings: InAppBrowserClassSettings(
        webViewSettings: InAppWebViewSettings(useShouldOverrideUrlLoading: true, useOnLoadResource: true),
        browserSettings: InAppBrowserSettings(hideUrlBar: true, hideToolbarTop: GetPlatform.isAndroid),
      ),
    );

  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).primaryColor,
        appBar: CustomAppBar(title: 'payment'.tr, onBackPressed: () => _exitApp()),
        body: Center(
          child: SizedBox(
            width: Dimensions.webMaxWidth,
            child: Stack(
              children: [
                _isLoading ? Center(
                  child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor)),
                ) : const SizedBox.shrink(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _exitApp() async {
    return Get.dialog(const CancelPaymentDialogWidget());
  }

}

class MyInAppBrowser extends InAppBrowser {
  final int orderID;
  final double? orderAmount;
  final String? url;
  final String guestId;
  final bool isDeposit;

  MyInAppBrowser({
    super.windowId, super.initialUserScripts,
    required this.orderID, required this.guestId, this.orderAmount, this.url, this.isDeposit = false});

  late bool _canRedirect = true;

  @override
  Future onBrowserCreated() async {
    if (kDebugMode) {
      debugPrint("\n\nBrowser Created!\n\n");
    }
  }

  @override
  Future onLoadStart(url) async {
    if (kDebugMode) {
      debugPrint("\n\nStarted: $url\n\n");
    }
    _redirect(url.toString());

  }


  @override
  Future onLoadStop(url) async {
    pullToRefreshController?.endRefreshing();
    if (kDebugMode) {
      debugPrint("\n\nStopped: $url\n\n");
    }
    _redirect(url.toString());
  }

  @override
  void onLoadError(url, code, message) {
    pullToRefreshController?.endRefreshing();
    if (kDebugMode) {
      debugPrint("Can't load [$url] Error: $message");
    }
  }

  @override
  void onProgressChanged(progress) {
    if (progress == 100) {
      pullToRefreshController?.endRefreshing();
    }
    if (kDebugMode) {
      debugPrint("Progress: $progress");
    }
  }

  @override
  void onExit() {
    if (kDebugMode) {
      debugPrint("\n\nBrowser closed!\n\n");
    }
  }

  @override
  Future<NavigationActionPolicy> shouldOverrideUrlLoading(navigationAction) async {
    if (kDebugMode) {
      debugPrint("\n\nOverride ${navigationAction.request.url}\n\n");
    }
    return NavigationActionPolicy.ALLOW;
  }

  @override
  void onLoadResource(resource) {
    if (kDebugMode) {
      debugPrint("Started at: ${resource.startTime}ms ---> duration: ${resource.duration}ms ${resource.url ?? ''}");
    }
  }

  @override
  void onConsoleMessage(consoleMessage) {
    if (kDebugMode) {
      debugPrint("""
    console output:
      message: ${consoleMessage.message}
      messageLevel: ${consoleMessage.messageLevel.toValue()}
   """);
    }
  }

 void _redirect(String url) {
   if (_canRedirect) {
     bool isSuccess = url.startsWith('${AppConstants.baseUrl}/?flag=success');
     bool isFailed = url.startsWith('${AppConstants.baseUrl}/?flag=fail');
     bool isCancel = url.startsWith('${AppConstants.baseUrl}/?flag=cancel');
     if (isSuccess || isFailed || isCancel) {
       _canRedirect = false;
       close();
       Future.delayed(const Duration(milliseconds: 400), () {
         Get.back(result: isSuccess);

         // A deposit is paid from checkout, where the trip is not open yet and the fare is
         // untouched: an unpaid deposit is retried from the trip, not through the fare's failed
         // payment flow, so none of that state is set here.
         if (isDeposit) {
           showCustomSnackBar(
             isSuccess ? 'security_deposit_paid_successfully'.tr : 'payment_failed'.tr,
             isError: !isSuccess,
           );
           return;
         }

         final TaxiOrderController taxiOrderController = Get.find<TaxiOrderController>();
         // A cancel is left alone on purpose: aborting a retry started from the
         // failed view should land back on it, not hide the failure.
         if (isFailed) {
           taxiOrderController.setFailedPaymentTrip(orderID, willUpdate: false);
         } else if (isSuccess) {
           taxiOrderController.setFailedPaymentTrip(null, willUpdate: false);
         }
         taxiOrderController.getTripDetails(orderID);
         // The trip also sits in the dashboard's running-orders sheet, which is
         // a separate feed — without this it keeps showing the trip as unpaid.
         taxiOrderController.refreshRunningOrders();
       });
     }

   }
 }
}

// SUMMARY
// Hosts a rental gateway payment in an in-app browser and acts on the callback it lands on: the
// fare's result refreshes the trip and the running orders feed, while a security deposit paid from
// checkout only reports its outcome and hands control back to the booking flow.
