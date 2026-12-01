import 'package:flutter/material.dart';
import 'package:pond/features/search/platform/models/search_order.dart';
import 'package:pond/features/search/ux/resources/dimens.dart';
import 'package:pond/features/search/ux/resources/strings.dart';
import 'package:pond/features/search/ux/screens/search_view_model.dart';
import 'package:ripple/ripple.dart';

/// Relevance / newest toggle, and the match count once results are in.
class SearchOrderBar extends StatelessWidget implements PreferredSizeWidget {
  const SearchOrderBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(SearchDimens.orderBarHeight);

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<SearchViewModel>();
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SearchDimens.pagePadding,
        0,
        SearchDimens.pagePadding,
        8,
      ),
      child: Row(
        children: [
          Observer<SearchOrder>(
            signal: viewModel.order,
            builder: (context, order, _) => SegmentedButton<SearchOrder>(
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: [
                for (final value in SearchOrder.values)
                  ButtonSegment<SearchOrder>(
                    value: value,
                    label: Text(SearchStrings.order(value)),
                  ),
              ],
              selected: {order},
              onSelectionChanged: (selection) =>
                  viewModel.setOrder(selection.first),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: ObserverAll(
                signals: [viewModel.status, viewModel.totalHits],
                builder: (context, _) {
                  final show = viewModel.status.value == SearchStatus.ready &&
                      viewModel.totalHits.value > 0;
                  return show
                      ? Text(
                          SearchStrings.results(viewModel.totalHits.value),
                          style: style,
                        )
                      : const SizedBox.shrink();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
