import 'package:flutter/material.dart';
import 'package:pond/features/search/ux/resources/dimens.dart';
import 'package:pond/features/search/ux/widgets/search_field.dart';
import 'package:pond/features/search/ux/widgets/search_order_bar.dart';

/// A pinned bar: back button and search box, with the order toggle below.
class SearchHeader extends StatelessWidget {
  const SearchHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SliverAppBar(
      pinned: true,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: SearchDimens.toolbarHeight,
      titleSpacing: 0,
      title: const Padding(
        padding: EdgeInsets.only(right: SearchDimens.pagePadding),
        child: SearchField(),
      ),
      bottom: const SearchOrderBar(),
    );
  }
}
