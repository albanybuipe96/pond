import 'package:flutter/material.dart';
import 'package:pond/features/search/ux/screens/search_view_model.dart';
import 'package:pond/features/search/ux/widgets/search_failed_view.dart';
import 'package:pond/features/search/ux/widgets/search_recent_list.dart';
import 'package:pond/features/search/ux/widgets/search_results.dart';
import 'package:ripple/ripple.dart';

/// Everything under the header, as slivers, depending on [SearchStatus]:
/// recent searches, a spinner, the failure view, or the results.
class SearchBody extends StatelessWidget {
  const SearchBody({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<SearchViewModel>();
    return Observer<SearchStatus>(
      signal: viewModel.status,
      builder: (context, status, _) => switch (status) {
        SearchStatus.idle => const SearchRecentList(),
        SearchStatus.loading => const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          ),
        SearchStatus.failed => const SearchFailedView(),
        SearchStatus.ready => const SearchResults(),
      },
    );
  }
}
