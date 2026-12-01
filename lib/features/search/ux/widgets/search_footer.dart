import 'package:flutter/material.dart';
import 'package:pond/features/search/ux/resources/dimens.dart';
import 'package:pond/features/search/ux/resources/strings.dart';
import 'package:pond/features/search/ux/screens/search_view_model.dart';
import 'package:ripple/ripple.dart';

/// The last list item: a spinner while loading more, a retry after a failed
/// load, a note at the end.
class SearchFooter extends StatelessWidget {
  const SearchFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<SearchViewModel>();
    return ObserverAll(
      signals: [
        viewModel.isLoadingMore,
        viewModel.hasMore,
        viewModel.failure,
      ],
      builder: (context, _) {
        const padding = EdgeInsets.all(SearchDimens.footerPadding);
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
        if (viewModel.failure.value != null) {
          return Padding(
            padding: padding,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(SearchStrings.loadMoreFailed),
                TextButton(
                  onPressed: viewModel.loadMore,
                  child: const Text(SearchStrings.retry),
                ),
              ],
            ),
          );
        }
        if (!viewModel.hasMore.value) {
          return const Padding(
            padding: padding,
            child: Center(child: Text(SearchStrings.endOfResults)),
          );
        }
        return const SizedBox(height: SearchDimens.footerPadding);
      },
    );
  }
}
