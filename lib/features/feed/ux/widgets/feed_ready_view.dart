import 'package:flutter/material.dart';
import 'package:pond/features/feed/ux/resources/dimens.dart';
import 'package:pond/features/feed/ux/resources/strings.dart';
import 'package:pond/features/feed/ux/screens/feed_view_model.dart';
import 'package:pond/features/feed/ux/widgets/dismissible_failure_banner.dart';
import 'package:pond/features/feed/ux/widgets/feed_footer.dart';
import 'package:pond/features/feed/ux/widgets/story_tile.dart';
import 'package:pond/features/shared/platform/models/story.dart';
import 'package:ripple/ripple.dart';
import 'package:url_launcher/url_launcher.dart';

/// The list, with pull-to-refresh, infinite scroll, a failure banner and a
/// back-to-top button.
class FeedReadyView extends StatefulWidget {
  const FeedReadyView({super.key, required this.viewModel});

  final FeedViewModel viewModel;

  @override
  State<FeedReadyView> createState() => _FeedReadyViewState();
}

class _FeedReadyViewState extends State<FeedReadyView>
    with OwnsSignals<FeedReadyView> {
  // An explicit controller: a shared primary one would be attached to every
  // tab's scroll view once the shell uses IndexedStack.
  late final controller = own(ScrollController());
  late final showToTop = signal(false, label: 'feed.showToTop');

  FeedViewModel get _vm => widget.viewModel;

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

  Future<void> _open(Story story) async {
    final uri = Uri.tryParse(story.url!);
    final opened = uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(FeedStrings.cannotOpen)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            DismissibleFailureBanner(viewModel: _vm),
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: RefreshIndicator(
                  onRefresh: _vm.refresh,
                  child: ObserverAll(
                    signals: [_vm.visibleStories, _vm.compactRows],
                    builder: (context, _) {
                      final stories = _vm.visibleStories.value;
                      final compact = _vm.compactRows.value;
                      return ListView.builder(
                        controller: controller,
                        padding: const EdgeInsets.only(
                          bottom: FeedDimens.listBottom,
                        ),
                        itemCount: stories.length + 1,
                        itemBuilder: (context, index) {
                          if (index == stories.length) {
                            return FeedFooter(viewModel: _vm);
                          }
                          final story = stories[index];
                          return StoryTile(
                            key: ValueKey(story.id),
                            story: story,
                            compact: compact,
                            onTap:
                                story.url == null ? null : () => _open(story),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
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
