import 'package:flutter/material.dart';
import 'package:pond/features/shared/ux/resources/dimens.dart';
import 'package:pond/features/shared/ux/widgets/header_brand.dart';

/// The flexible area behind a [PondHeader]: a soft tonal wash with the large
/// title and subtitle that fade out as a compact title fades in.
class PondHeaderSpace extends StatelessWidget {
  const PondHeaderSpace({
    super.key,
    required this.title,
    required this.showMark,
    required this.backgroundColor,
    this.subtitle,
  });

  final String title;
  final bool showMark;
  final Color backgroundColor;
  final Widget? subtitle;

  @override
  Widget build(BuildContext context) {
    final settings =
        context.dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();

    // 0 when fully expanded, 1 when collapsed to the toolbar.
    var collapse = 1.0;
    if (settings != null) {
      final range = settings.maxExtent - settings.minExtent;
      if (range > 0) {
        collapse = ((settings.maxExtent - settings.currentExtent) / range)
            .clamp(0.0, 1.0)
            .toDouble();
      }
    }
    final expandedOpacity = (1 - collapse * 1.6).clamp(0.0, 1.0).toDouble();
    final collapsedOpacity = ((collapse - 0.5) * 2).clamp(0.0, 1.0).toDouble();

    final tint = Theme.of(context)
        .colorScheme
        .primaryContainer
        .withValues(alpha: 0.6 * (1 - collapse));
    final topInset = MediaQuery.paddingOf(context).top;

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [tint, backgroundColor],
            ),
          ),
        ),
        Positioned(
          left: HeaderDimens.horizontalPadding,
          right: HeaderDimens.collapsedActionsReserve,
          top: topInset,
          height: HeaderDimens.toolbarHeight,
          child: Opacity(
            opacity: collapsedOpacity,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: HeaderBrand(
                title: title,
                showMark: showMark,
                large: false,
              ),
            ),
          ),
        ),
        Positioned(
          left: HeaderDimens.horizontalPadding,
          right: HeaderDimens.horizontalPadding,
          bottom: HeaderDimens.expandedBottomPadding,
          child: Opacity(
            opacity: expandedOpacity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeaderBrand(title: title, showMark: showMark, large: true),
                if (subtitle != null) ...[
                  const SizedBox(height: HeaderDimens.subtitleGap),
                  subtitle!,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
