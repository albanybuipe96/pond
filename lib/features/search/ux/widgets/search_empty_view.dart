import 'package:flutter/material.dart';
import 'package:pond/features/search/ux/resources/strings.dart';
import 'package:pond/features/search/ux/screens/search_view_model.dart';
import 'package:pond/features/search/ux/widgets/search_message.dart';
import 'package:ripple/ripple.dart';

/// Shown, as a sliver, when a search finished with no matches.
class SearchEmptyView extends StatelessWidget {
  const SearchEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<SearchViewModel>();
    return SliverFillRemaining(
      hasScrollBody: false,
      // The query that was searched, not the one being typed.
      child: Observer<String>(
        signal: viewModel.searched,
        builder: (context, query, _) => SearchMessage(
          icon: Icons.search_off_rounded,
          title: SearchStrings.noResultsTitle,
          detail: SearchStrings.noResultsDetail(query),
        ),
      ),
    );
  }
}
