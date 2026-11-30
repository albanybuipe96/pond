import 'package:flutter/material.dart';
import 'package:pond/features/feed/ux/resources/dimens.dart';
import 'package:pond/features/feed/ux/resources/strings.dart';
import 'package:pond/features/feed/ux/screens/feed_view_model.dart';
import 'package:ripple/ripple.dart';

/// The last list item: a spinner while loading more, a note at the end.
class FeedFooter extends StatelessWidget {
  const FeedFooter({super.key, required this.viewModel});

  final FeedViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ObserverAll(
      signals: [viewModel.isLoadingMore, viewModel.hasMore],
      builder: (context, _) {
        const padding = EdgeInsets.all(FeedDimens.footerPadding);
        if (viewModel.isLoadingMore.value) {
          return const Padding(
            padding: padding,
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        if (!viewModel.hasMore.value) {
          return const Padding(
            padding: padding,
            child: Center(child: Text(FeedStrings.endOfFeed)),
          );
        }
        return const SizedBox(height: FeedDimens.footerPadding);
      },
    );
  }
}
