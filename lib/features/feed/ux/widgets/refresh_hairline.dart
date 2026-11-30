import 'package:flutter/material.dart';
import 'package:pond/features/feed/ux/resources/dimens.dart';
import 'package:pond/features/feed/ux/screens/feed_view_model.dart';
import 'package:ripple/ripple.dart';

/// A thin progress line along the bottom of the header while the feed loads.
class RefreshHairline extends StatelessWidget implements PreferredSizeWidget {
  const RefreshHairline({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(FeedDimens.progressHeight);

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<FeedViewModel>();
    return Observer<bool>(
      signal: viewModel.isRefreshing,
      builder: (context, refreshing, _) => refreshing
          ? const LinearProgressIndicator(
              minHeight: FeedDimens.progressHeight,
              backgroundColor: Colors.transparent,
            )
          : const SizedBox(height: FeedDimens.progressHeight),
    );
  }
}
