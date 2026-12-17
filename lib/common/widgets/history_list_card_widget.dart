import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';

class HistoryListCard extends StatelessWidget {
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  const HistoryListCard({super.key, required this.itemCount, required this.itemBuilder});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: ProfileTokens.of(context).cardDecoration(),
      child: ListView.builder(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      ),
    );
  }
}

class HistoryShimmerCard extends StatelessWidget {
  const HistoryShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color bone = Theme.of(context).shadowColor;

    Widget bar(double width) => Container(height: 10, width: width, decoration: BoxDecoration(color: bone, borderRadius: BorderRadius.circular(4)));

    return HistoryListCard(
      itemCount: 6,
      itemBuilder: (context, index) => Column(children: [
        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Shimmer(
            duration: const Duration(seconds: 2),
            child: Row(children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(color: bone, borderRadius: BorderRadius.circular(Dimensions.radiusDefault))),
              const SizedBox(width: Dimensions.paddingSizeDefault),

              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                bar(70),
                const SizedBox(height: Dimensions.paddingSizeSmall),

                bar(120),
              ])),

              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                bar(60),
                const SizedBox(height: Dimensions.paddingSizeSmall),

                bar(40),
              ]),
            ]),
          ),
        ),

        if(index != 5) Divider(height: 1, thickness: 1, indent: 72, color: t.divider),
      ]),
    );
  }
}

// SUMMARY
// Outlined card that holds a wallet or loyalty history list, and the matching grey placeholder card shown
// while the history is loading.
