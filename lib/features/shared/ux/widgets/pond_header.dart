import 'package:flutter/material.dart';
import 'package:pond/features/shared/ux/resources/dimens.dart';
import 'package:pond/features/shared/ux/widgets/pond_header_space.dart';

/// The app's header sliver: a large title with an optional brand mark and
/// subtitle that collapses into a compact, pinned bar. Put it first in a
/// CustomScrollView.
class PondHeader extends StatelessWidget {
  const PondHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.bottom,
    this.showMark = true,
    this.backgroundColor,
  });

  final String title;

  /// Shown under the title while expanded, and faded out on collapse.
  final Widget? subtitle;
  final List<Widget> actions;

  /// A thin strip under the bar, for example a progress indicator.
  final PreferredSizeWidget? bottom;
  final bool showMark;

  /// Defaults to the theme's surface. Match the page behind the header.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = backgroundColor ?? scheme.surface;
    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      shadowColor: scheme.shadow.withValues(alpha: 0.3),
      scrolledUnderElevation: HeaderDimens.scrolledUnderElevation,
      toolbarHeight: HeaderDimens.toolbarHeight,
      expandedHeight: subtitle == null
          ? HeaderDimens.expandedHeight
          : HeaderDimens.expandedHeightWithSubtitle,
      actions: [
        ...actions,
        const SizedBox(width: HeaderDimens.actionsEndPadding),
      ],
      bottom: bottom,
      flexibleSpace: PondHeaderSpace(
        title: title,
        showMark: showMark,
        backgroundColor: background,
        subtitle: subtitle,
      ),
    );
  }
}
