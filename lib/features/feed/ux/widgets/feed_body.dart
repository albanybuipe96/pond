import 'package:flutter/material.dart';
import 'package:pond/features/feed/ux/screens/feed_view_model.dart';
import 'package:pond/features/feed/ux/widgets/dismissible_failure_banner.dart';
import 'package:pond/features/feed/ux/widgets/feed_failed_view.dart';
import 'package:pond/features/feed/ux/widgets/feed_footer.dart';
import 'package:pond/features/feed/ux/widgets/feed_story_list.dart';
import 'package:ripple/ripple.dart';

/// Everything under the header, as slivers: a spinner, the failure view, or
/// the banner, rows and footer, depending on [FeedStatus].
class FeedBody extends StatelessWidget {
  const FeedBody({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<FeedViewModel>();
    return Observer<FeedStatus>(
      signal: viewModel.status,
      builder: (context, status, _) => switch (status) {
        FeedStatus.loading => const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          ),
        FeedStatus.failed => const SliverFillRemaining(
            hasScrollBody: false,
            child: FeedFailedView(),
          ),
        FeedStatus.ready => const SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(child: DismissibleFailureBanner()),
              FeedStoryList(),
              SliverToBoxAdapter(child: FeedFooter()),
            ],
          ),
      },
    );
  }
}
