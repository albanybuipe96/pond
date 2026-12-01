import 'package:flutter/material.dart';
import 'package:pond/features/feed/ux/resources/dimens.dart';
import 'package:pond/features/feed/ux/resources/strings.dart';
import 'package:pond/features/feed/ux/screens/feed_view_model.dart';
import 'package:pond/features/feed/ux/widgets/feed_body.dart';
import 'package:pond/features/feed/ux/widgets/feed_header.dart';
import 'package:pond/features/shared/ux/resources/dimens.dart';
import 'package:ripple/ripple.dart';

/// One scroll view for every state: the header on top, then whatever
/// [FeedBody] shows. Adds pull-to-refresh, infinite scroll and a
/// back-to-top button.
class FeedView extends StatefulWidget {
  const FeedView({super.key, required this.onOpenSearch});

  /// Opens the search screen from the header's search button.
  final VoidCallback onOpenSearch;

  @override
  State<FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends State<FeedView> with OwnsSignals<FeedView> {
  // An explicit controller: a shared primary one would be attached to every
  // tab's scroll view because the shell uses an IndexedStack.
  late final controller = own(ScrollController());
  late final showToTop = signal(false, label: 'feed.showToTop');

  FeedViewModel get _vm => context.of<FeedViewModel>();

  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    showToTop.value = metrics.pixels > FeedDimens.toTopThreshold;
    if (metrics.pixels >=
        metrics.maxScrollExtent - FeedDimens.loadMoreThreshold) {
      _vm.loadMore(); // ignored while a load is running
    }
    return false;
  }

  void _scrollToTop() => controller.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: RefreshIndicator(
            onRefresh: _vm.refresh,
            // Start below the pinned bar instead of under the header.
            edgeOffset: MediaQuery.paddingOf(context).top +
                HeaderDimens.toolbarHeight,
            child: CustomScrollView(
              controller: controller,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                FeedHeader(onOpenSearch: widget.onOpenSearch),
                const FeedBody(),
                const SliverToBoxAdapter(
                  child: SizedBox(height: FeedDimens.listBottom),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: FeedDimens.fabMargin,
          bottom: FeedDimens.fabMargin,
          // Only this button rebuilds when the flag flips, never the list.
          child: Local<bool>.shared(
            showToTop,
            builder: (context, show, _) => IgnorePointer(
              ignoring: !show.value,
              child: AnimatedScale(
                scale: show.value ? 1 : 0,
                duration: const Duration(milliseconds: 150),
                child: FloatingActionButton.small(
                  tooltip: FeedStrings.toTop,
                  onPressed: _scrollToTop,
                  child: const Icon(Icons.keyboard_arrow_up_rounded),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
