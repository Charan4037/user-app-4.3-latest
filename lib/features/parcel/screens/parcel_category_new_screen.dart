import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/common/widgets/title_widget.dart';
import 'package:sixam_mart/features/banner/controllers/banner_controller.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/parcel/controllers/parcel_controller.dart';
import 'package:sixam_mart/features/parcel/domain/models/parcel_category_model.dart';
import 'package:sixam_mart/features/pro/controllers/pro_controller.dart';
import 'package:sixam_mart/features/pro/screens/subscription_plan_screen.dart';
import 'package:sixam_mart/features/pro/widgets/pro_plan_banner_widget.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/features/dashboard/widgets/banner_slider.dart';
import 'package:sixam_mart/features/parcel/widgets/all_parcel_type_bottom_sheet.dart';
import 'package:sixam_mart/features/parcel/widgets/need_help_to_getting_start_widget.dart';
import 'package:sixam_mart/features/parcel/widgets/parcel_category_card_widget.dart';
import 'package:sixam_mart/features/parcel/widgets/set_parcel_information_bottom_sheet.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';


class ParcelCategoryNewScreen extends StatefulWidget {
  const ParcelCategoryNewScreen({super.key});

  @override
  State<ParcelCategoryNewScreen> createState() => _ParcelCategoryNewScreenState();
}

class _ParcelCategoryNewScreenState extends State<ParcelCategoryNewScreen> {
  static const double _experienceCardHeight = 124;

  @override
  void initState() {
    super.initState();
    if(AuthHelper.isLoggedIn() && Get.find<ProfileController>().userInfoModel == null) {
      Get.find<ProfileController>().getUserInfo();
    }
    Get.find<BannerController>().getParcelOtherBannerList(true);
    Get.find<ParcelController>().getParcelCategoryList();
    Get.find<ParcelController>().getWhyChooseDetails();
    Get.find<ParcelController>().getVideoContentDetails();
  }

  @override
  Widget build(BuildContext context) {
    bool isDesktop = ResponsiveHelper.isDesktop(context);
    return GetBuilder<ParcelController>(builder: (parcelController) {
      return GetBuilder<BannerController>(builder: (bannerController) {
        return SizedBox(width: Dimensions.webMaxWidth,
          child: Column(crossAxisAlignment: isDesktop ? CrossAxisAlignment.center : CrossAxisAlignment.start, children: [

            const SizedBox(height: Dimensions.paddingSizeLarge),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 0 : Dimensions.paddingSizeDefault),
              child: TitleWidget(title: 'what_would_you_like_to_send'.tr),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            parcelController.parcelCategoryList != null ? parcelController.parcelCategoryList!.isNotEmpty ? _ParcelCategoryGridView(
              categories: parcelController.parcelCategoryList!,
              isDesktop: isDesktop,
            ) : Center(child: Text('no_parcel_category_found'.tr)) : ParcelShimmer(isEnabled: parcelController.parcelCategoryList == null, isDeliveryItem: true),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            const Padding(
              padding : EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
              child: NeedHelpToGettingStartWidget(),
            ),

            // pro plan banner
            const SizedBox(height: Dimensions.paddingSizeDefault,),
            const  _ParcelProPlanBanner(),

            const SizedBox(height: Dimensions.paddingSizeDefault,),
            bannerController.parcelOtherBannerModel != null && bannerController.parcelOtherBannerModel!.banners != null ? bannerController.parcelOtherBannerModel!.banners!.isNotEmpty ?
                BannerSliderWidget(bannerList: bannerController.parcelOtherBannerModel!.banners!)
             : const SizedBox() : const BannerSliderShimmer(),
            SizedBox(height: isDesktop ? Dimensions.paddingSizeExtraLarge : Dimensions.paddingSizeLarge),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 0 : Dimensions.paddingSizeDefault),
              child: TitleWidget(title: 'why_choose_us'.tr),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            parcelController.whyChooseDetails != null ? isDesktop ? webExperienceView(isDesktop, parcelController) : mobileExperienceView(isDesktop, parcelController)
                : ParcelShimmer(isEnabled: parcelController.parcelCategoryList == null, isDeliveryItem: false),
            const SizedBox(height: Dimensions.paddingSizeLarge),

          ]));
      });
    });
  }

  Widget webExperienceView(bool isDesktop, ParcelController parcelController) {
    return GridView.builder(
      controller: ScrollController(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 3 : ResponsiveHelper.isTab(context) ? 2 : 1,
        crossAxisSpacing: Dimensions.paddingSizeDefault,
        mainAxisSpacing: Dimensions.paddingSizeDefault,
        mainAxisExtent: _experienceCardHeight,
      ),
      itemCount: parcelController.whyChooseDetails!.banners!.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) {
        return _ExperienceCardWidget(
          index: index,
          image: '${parcelController.whyChooseDetails!.banners![index].imageFullUrl}',
          title: parcelController.whyChooseDetails!.banners![index].title!,
          description: parcelController.whyChooseDetails!.banners![index].shortDescription!,
        );
      },
    );
  }

  Widget mobileExperienceView(bool isDesktop, ParcelController parcelController) {
    final bool isLtr = Get.find<LocalizationController>().isLtr;
    return SizedBox(
      height: _experienceCardHeight,
      child: ListView.separated(
        itemCount: parcelController.whyChooseDetails!.banners!.length,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
        separatorBuilder: (_, _) => const SizedBox(width: Dimensions.paddingSizeSmall),
        itemBuilder: (context, index) {
          return SizedBox(
            width: context.width * 0.68,
            child: _ExperienceCardWidget(
              index: index,
              image: '${parcelController.whyChooseDetails!.banners![index].imageFullUrl}',
              title: parcelController.whyChooseDetails!.banners![index].title!,
              description: parcelController.whyChooseDetails!.banners![index].shortDescription!,
              isLtr: isLtr,
            ),
          );
        },
      ),
    );
  }
}

class _ExperienceCardWidget extends StatelessWidget {
  final int index;
  final String image;
  final String title;
  final String description;
  final bool isLtr;
  const _ExperienceCardWidget({
    required this.index,
    required this.image,
    required this.title,
    required this.description,
    this.isLtr = true,
  });

  @override
  Widget build(BuildContext context) {
    final Color brand = ProfileTokens.of(context).headerColor;
    final List<Color> colors = index.isEven
        ? [brand, Color.lerp(brand, Colors.black, 0.35)!]
        : const [Color(0xFF34343F), Color(0xFF15151B)];

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      ),
      child: Stack(children: [
        PositionedDirectional(
          end: 10, bottom: -14,
          child: Text(
            '0${index + 1}',
            style: robotoBold.copyWith(fontSize: 64, height: 1, color: Colors.white.withValues(alpha: 0.10)),
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              height: 46, width: 46,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: CustomImage(
                image: image, height: 28, width: 28,
                cacheWidth: ImageCacheHelper.pixels(context, 28),
              ),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall + 2),

            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(
                  title,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: Colors.white),
                ),
                const SizedBox(height: 4),

                Text(
                  description,
                  maxLines: 3, overflow: TextOverflow.ellipsis,
                  style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white.withValues(alpha: 0.82)),
                ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}


class _ParcelCategoryGrid {
  const _ParcelCategoryGrid._();

  static const int visibleCount = 4;

  static SliverGridDelegateWithFixedCrossAxisCount delegate(bool isDesktop) => ParcelCategoryCardWidget.gridDelegate(isDesktop);

  static EdgeInsets padding(bool isDesktop) =>
      EdgeInsets.symmetric(horizontal: isDesktop ? 0 : Dimensions.paddingSizeDefault);
}

class _ParcelCategoryGridView extends StatelessWidget {
  final List<ParcelCategoryModel> categories;
  final bool isDesktop;
  const _ParcelCategoryGridView({required this.categories, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final bool hasExtra = categories.length > _ParcelCategoryGrid.visibleCount;
    final int visibleCount = hasExtra ? _ParcelCategoryGrid.visibleCount : categories.length;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      GridView.builder(
        controller: ScrollController(),
        gridDelegate: _ParcelCategoryGrid.delegate(isDesktop),
        itemCount: visibleCount,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: _ParcelCategoryGrid.padding(isDesktop),
        itemBuilder: (context, index) {
          return ParcelCategoryCardWidget(
            image: '${categories[index].imageFullUrl}',
            itemName: categories[index].name ?? '',
            description: categories[index].description ?? '',
            colorIndex: index,
            onTap: () => SetParcelInformationBottomSheet.startFromCategory(categories[index]),
          );
        },
      ),

      if (hasExtra) Padding(
        padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault, 0),
        child: InkWell(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (con) => const AllParcelTypeBottomSheet(),
            );
          },
          borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
          child: Container(
            height: 46, width: double.infinity,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('see_more'.tr, style: robotoBold.copyWith(color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeDefault)),
              const SizedBox(width: Dimensions.paddingSizeExtraSmall),
              Icon(Icons.keyboard_arrow_down_rounded, color: Theme.of(context).primaryColor, size: 22),
            ]),
          ),
        ),
      ),
    ]);
  }
}


class ParcelShimmer extends StatelessWidget {
  final bool isEnabled;
  final bool isDeliveryItem;
  const ParcelShimmer({super.key, required this.isEnabled, required this.isDeliveryItem});

  @override
  Widget build(BuildContext context) {
    bool isDesktop = ResponsiveHelper.isDesktop(context);

    if (!isDeliveryItem && !isDesktop) {
      return SizedBox(
        height: _ParcelCategoryNewScreenState._experienceCardHeight,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: 4,
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
          physics: const NeverScrollableScrollPhysics(),
          separatorBuilder: (_, _) => const SizedBox(width: Dimensions.paddingSizeSmall),
          itemBuilder: (context, index) {
            return SizedBox(
              width: MediaQuery.sizeOf(context).width * 0.68,
              child: _ExperienceShimmerCard(isEnabled: isEnabled),
            );
          },
        ),
      );
    }

    return GridView.builder(
      gridDelegate: isDeliveryItem ? _ParcelCategoryGrid.delegate(isDesktop) : const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: Dimensions.paddingSizeDefault,
        mainAxisSpacing: Dimensions.paddingSizeDefault,
        mainAxisExtent: 140,
      ),
      // Exactly what the grid will settle on, so the section does not resize
      // under the customer when the categories land.
      itemCount: isDeliveryItem ? _ParcelCategoryGrid.visibleCount : 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: isDeliveryItem
          ? _ParcelCategoryGrid.padding(isDesktop)
          : EdgeInsets.symmetric(horizontal: isDesktop ? 0 : Dimensions.paddingSizeLarge),
      itemBuilder: (context, index) {
        if (!isDeliveryItem) {
          return _ExperienceShimmerCard(isEnabled: isEnabled);
        }
        return _ParcelCategoryShimmerCard(isEnabled: isEnabled);
      },
    );
  }
}

class _ParcelCategoryShimmerCard extends StatelessWidget {
  final bool isEnabled;

  const _ParcelCategoryShimmerCard({required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens tokens = ProfileTokens.of(context);
    final Color bar = Theme.of(context).disabledColor.withValues(alpha: 0.20);

    return Container(
      decoration: tokens.cardDecoration(),
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall + 2),
      child: Shimmer(
        duration: const Duration(seconds: 2),
        enabled: isEnabled,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: 52, width: 52,
            decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(Dimensions.radiusDefault + 2)),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          _Bar(height: 13, color: bar, widthFactor: 0.6),
          const SizedBox(height: 8),
          _Bar(height: 9, color: bar),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          _Bar(height: 9, color: bar, widthFactor: 0.55),
        ]),
      ),
    );
  }
}

/// One placeholder line. [widthFactor] shortens it to suggest a ragged last
/// line of text rather than a solid block.
class _Bar extends StatelessWidget {
  final double height;
  final Color color;
  final double widthFactor;

  const _Bar({required this.height, required this.color, this.widthFactor = 1});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
        ),
      ),
    );
  }
}

class _ParcelProPlanBanner extends StatelessWidget {
  const _ParcelProPlanBanner();

  @override
  Widget build(BuildContext context) {
    if (!Get.find<SplashController>().proMemberStatus) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      child: ProPlanBannerWidget(
        onSubscribe: () {
          Get.find<ProController>().saveCurrentPath(route: RouteHelper.getMainRoute('home'));
          SubscriptionPlanScreen.open();
        },
      ),
    );
  }
}

class _ExperienceShimmerCard extends StatelessWidget {
  final bool isEnabled;
  const _ExperienceShimmerCard({required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    final Color bar = Theme.of(context).disabledColor.withValues(alpha: 0.20);

    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: ProfileTokens.of(context).cardDecoration(),
      child: Shimmer(
        duration: const Duration(seconds: 2),
        enabled: isEnabled,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: 48, width: 48,
            decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(Dimensions.radiusDefault + 2)),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall + 2),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _Bar(height: 13, color: bar, widthFactor: 0.6),
            const SizedBox(height: 8),
            _Bar(height: 9, color: bar),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            _Bar(height: 9, color: bar, widthFactor: 0.55),
          ])),
        ]),
      ),
    );
  }
}

class VideoContentDetailsShimmer extends StatelessWidget {
  const VideoContentDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveHelper.isDesktop(context) ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

      Expanded(
        child: Container(
          width: MediaQuery.sizeOf(context).width,
          height: 350,
          padding: const EdgeInsets.only(top: Dimensions.paddingSizeDefault),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          ),
        ),
      ),
      const SizedBox(width: 125),

      Expanded(
        child: ListView.builder(
          physics: const ScrollPhysics(),
          shrinkWrap: true,
          itemCount: 6,
          itemBuilder: (context, index) {
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              Row(children: [
                Container(
                  height: 14, width: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(width: Dimensions.paddingSizeDefault),

                Container(height: 15, width: 200, color: Colors.grey[300]),
              ]),

              Container(
                padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall, horizontal: 22.5),
                margin: const EdgeInsets.only(left: 7),
                decoration: BoxDecoration(
                    border: index == 6 - 1 ? null : Border(left: BorderSide(width: 1, color: Theme.of(context).disabledColor))),
                child: Container(height: 15, width: 100, color: Colors.grey[300]),
              ),
            ]);
          },
        ),
      ),
    ]) : Column(children: [

      Container(
        width: MediaQuery.sizeOf(context).width,
        height: 185,
        padding: const EdgeInsets.only(top: Dimensions.paddingSizeDefault),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        ),
      ),
      const SizedBox(height: Dimensions.paddingSizeLarge),

      ListView.builder(
        physics: const ScrollPhysics(),
        shrinkWrap: true,
        itemCount: 6,
        itemBuilder: (context, index) {
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Row(children: [
              Container(
                height: 14, width: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeDefault),

              Container(height: 15, width: 200, color: Colors.grey[300]),
            ]),

            Container(
              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall, horizontal: 22.5),
              margin: const EdgeInsets.only(left: 7),
              decoration: BoxDecoration(
                  border: index == 6 - 1 ? null : Border(left: BorderSide(width: 1, color: Theme.of(context).disabledColor))),
              child: Container(height: 15, width: 100, color: Colors.grey[300]),
            ),
          ]);
        },
      ),
    ]);
  }
}

// SUMMARY
// Parcel home body: the parcel-type cards, help and Pro banners, promo slider and the "Why choose us" cards, plus their loading placeholders and the video-content skeleton.
