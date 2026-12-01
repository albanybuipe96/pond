import 'package:flutter/material.dart';
import 'package:pond/features/feed/ux/resources/strings.dart';
import 'package:pond/features/feed/ux/widgets/feed_header_subtitle.dart';
import 'package:pond/features/feed/ux/widgets/refresh_hairline.dart';
import 'package:pond/features/feed/ux/widgets/sort_menu_button.dart';
import 'package:pond/features/shared/ux/widgets/pond_header.dart';

/// Pond's header, with the feed's own pieces: category and sort pills, a sort
/// menu, a search button and a refresh hairline.
class FeedHeader extends StatelessWidget {
  const FeedHeader({super.key, required this.onOpenSearch});

  final VoidCallback onOpenSearch;

  @override
  Widget build(BuildContext context) {
    return PondHeader(
      title: FeedStrings.title,
      subtitle: const FeedHeaderSubtitle(),
      actions: [
        const SortMenuButton(),
        IconButton(
          tooltip: FeedStrings.searchTooltip,
          onPressed: onOpenSearch,
          icon: const Icon(Icons.search_rounded),
        ),
      ],
      bottom: const RefreshHairline(),
    );
  }
}
