import 'package:flutter/material.dart';
import 'package:pond/features/search/ux/resources/dimens.dart';
import 'package:pond/features/search/ux/screens/search_view_model.dart';
import 'package:pond/features/search/ux/widgets/search_body.dart';
import 'package:pond/features/search/ux/widgets/search_header.dart';
import 'package:ripple/ripple.dart';

/// One scroll view for every state: the header on top, then whatever
/// [SearchBody] shows. Adds infinite scroll.
class SearchView extends StatelessWidget {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<SearchViewModel>();
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        final metrics = notification.metrics;
        if (metrics.pixels >=
            metrics.maxScrollExtent - SearchDimens.loadMoreThreshold) {
          viewModel.loadMore(); // ignored while a load is running
        }
        return false;
      },
      child: const CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SearchHeader(),
          SearchBody(),
          SliverToBoxAdapter(child: SizedBox(height: SearchDimens.bottomSpace)),
        ],
      ),
    );
  }
}
