import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/header_icon_buttons.dart';
import 'package:sixam_mart/common/widgets/verified_chip.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/taxi_add_favourite_view.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/taxi_vendor_model.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/vendor_banner_model.dart';
import 'package:sixam_mart/features/rental_module/vendor/widgets/provider_banner_widget.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ProviderSliverHeader extends StatelessWidget {
  final TaxiVendorModel vendor;
  final List<VendorBannerModel>? banners;
  final VoidCallback onSearch;

  const ProviderSliverHeader({
    super.key,
    required this.vendor,
    required this.banners,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.paddingOf(context).top;
    final double bannerHeight = (MediaQuery.sizeOf(context).width / 2)
        .clamp(160.0, 320.0)
        .toDouble();
    final double maxHeight = bannerHeight - topPadding;
    final double minHeight = 52 + topPadding;

    return SliverAppBar(
      pinned: true,
      expandedHeight: maxHeight,
      collapsedHeight: 52,
      toolbarHeight: 52,
      backgroundColor: Theme.of(context).cardColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      actions: const [SizedBox()],
      flexibleSpace: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double collapse =
              ((maxHeight - constraints.maxHeight) / (maxHeight - minHeight))
                  .clamp(0.0, 1.0);
          final double coverOpacity = (1 - collapse * 1.6).clamp(0.0, 1.0);
          final double barOpacity = ((collapse - 0.55) / 0.45).clamp(0.0, 1.0);
          final double verifiedOpacity = (1 - collapse * 2).clamp(0.0, 1.0);
          final double titleProgress = ((collapse - 0.8) / 0.2).clamp(0.0, 1.0);

          return Stack(
            fit: StackFit.expand,
            children: [
              Container(color: Theme.of(context).cardColor),

              Opacity(
                opacity: coverOpacity,
                child: IgnorePointer(
                  ignoring: collapse > 0.5,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: (banners != null && banners!.isNotEmpty)
                            ? ProviderBannerWidget(banners: banners!, height: constraints.maxHeight)
                            : CustomImage(image: vendor.coverPhotoFullUrl ?? '', fit: BoxFit.fill),
                      ),

                      PositionedDirectional(
                        top: topPadding + 12,
                        start: Dimensions.paddingSizeDefault,
                        child: HeaderCircleButton(
                          onTap: Get.back,
                          child: const Icon(Icons.arrow_back, size: 24),
                        ),
                      ),

                      PositionedDirectional(
                        top: topPadding + 12,
                        end: Dimensions.paddingSizeDefault,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            HeaderCircleButton(
                              onTap: onSearch,
                              child: const Icon(
                                CupertinoIcons.search,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: Dimensions.paddingSizeSmall),
                            HeaderCircleButton(
                              child: TaxiAddFavouriteView(
                                providerId: vendor.id,
                                favIconSize: 24,
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (vendor.verifiedSeller == 1 && verifiedOpacity > 0)
                        Positioned(
                          left: Dimensions.paddingSizeDefault,
                          bottom: Dimensions.paddingSizeDefault,
                          child: Opacity(
                            opacity: verifiedOpacity,
                            child: const VerifiedChip(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              Align(
                alignment: Alignment.topCenter,
                child: Opacity(
                  opacity: barOpacity,
                  child: IgnorePointer(
                    ignoring: collapse < 0.5,
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: topPadding,
                        left: Dimensions.paddingSizeDefault,
                        right: Dimensions.paddingSizeDefault,
                      ),
                      child: Container(
                        height: 52,
                        alignment: Alignment.bottomCenter,
                        padding: const EdgeInsets.only(
                          bottom: Dimensions.paddingSizeSmall,
                        ),
                        child: Row(
                          children: [
                            HeaderSoftButton(
                              onTap: Get.back,
                              child: const Icon(Icons.arrow_back, size: 24),
                            ),
                            const SizedBox(width: Dimensions.paddingSizeSmall),
                            Expanded(
                              child: ClipRect(
                                child: Transform.translate(
                                  offset: Offset(0, (1 - titleProgress) * 14),
                                  child: Opacity(
                                    opacity: titleProgress,
                                    child: Text(
                                      vendor.name ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: robotoBold.copyWith(
                                        fontSize: Dimensions.fontSizeLarge,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: Dimensions.paddingSizeSmall),
                            HeaderSoftButton(
                              onTap: onSearch,
                              child: const Icon(
                                CupertinoIcons.search,
                                size: 24,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// SUMMARY
// Collapsing top bar of the rental provider page. Shows the banner carousel, or the cover photo when there are no banners, with back, search and favourite
// buttons and a verified chip, then folds into a slim bar holding the provider name and a search button.
