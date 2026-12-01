import 'package:flutter/material.dart';
import 'package:pond/features/search/ux/resources/dimens.dart';
import 'package:pond/features/search/ux/resources/strings.dart';
import 'package:pond/features/search/ux/screens/search_view_model.dart';
import 'package:pond/features/search/ux/widgets/search_message.dart';
import 'package:ripple/ripple.dart';

/// Shown, as slivers, while the box is blank: past searches with a remove
/// button each and a clear-all, or a hint when there are none.
class SearchRecentList extends StatelessWidget {
  const SearchRecentList({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<SearchViewModel>();
    return Observer<List<String>>(
      signal: viewModel.recent,
      builder: (context, recent, _) {
        if (recent.isEmpty) {
          return const SliverFillRemaining(
            hasScrollBody: false,
            child: SearchMessage(
              icon: Icons.search_rounded,
              title: SearchStrings.emptyTitle,
              detail: SearchStrings.emptyDetail,
            ),
          );
        }
        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(
                  left: SearchDimens.pagePadding,
                  right: 4,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        SearchStrings.recent,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    TextButton(
                      onPressed: viewModel.clearRecent,
                      child: const Text(SearchStrings.clearAll),
                    ),
                  ],
                ),
              ),
            ),
            SliverList.builder(
              itemCount: recent.length,
              itemBuilder: (context, index) {
                final query = recent[index];
                return ListTile(
                  key: ValueKey(query),
                  contentPadding: const EdgeInsets.only(
                    left: SearchDimens.pagePadding,
                    right: 4,
                  ),
                  leading: const Icon(Icons.history_rounded),
                  title: Text(query, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    tooltip: SearchStrings.removeTooltip,
                    onPressed: () => viewModel.removeRecent(query),
                    icon: const Icon(Icons.close_rounded),
                  ),
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    viewModel.selectRecent(query);
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }
}
