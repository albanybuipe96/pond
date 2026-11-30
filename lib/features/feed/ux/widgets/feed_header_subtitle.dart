import 'package:flutter/material.dart';
import 'package:pond/features/feed/ux/screens/feed_view_model.dart';
import 'package:pond/features/shared/ux/resources/dimens.dart';
import 'package:pond/features/shared/ux/resources/icons.dart';
import 'package:pond/features/shared/ux/resources/labels.dart';
import 'package:pond/features/shared/ux/widgets/info_pill.dart';
import 'package:ripple/ripple.dart';

/// The category and sort currently applied, as two pills under the title.
class FeedHeaderSubtitle extends StatelessWidget {
  const FeedHeaderSubtitle({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<FeedViewModel>();
    return ObserverAll(
      signals: [viewModel.category, viewModel.sort],
      builder: (context, _) {
        final category = viewModel.category.value;
        final sort = viewModel.sort.value;
        return Wrap(
          spacing: HeaderDimens.pillGap,
          runSpacing: HeaderDimens.pillRunGap,
          children: [
            InfoPill(
              icon: SharedIcons.feedCategory(category),
              label: SharedLabels.feedCategory(category),
            ),
            InfoPill(
              icon: SharedIcons.storySort(sort),
              label: SharedLabels.storySort(sort),
            ),
          ],
        );
      },
    );
  }
}
