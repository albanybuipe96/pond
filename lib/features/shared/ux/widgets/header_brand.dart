import 'package:flutter/material.dart';
import 'package:pond/features/shared/ux/resources/dimens.dart';
import 'package:pond/features/shared/ux/widgets/ripple_mark.dart';

/// The header's title, optionally led by the Pond mark. [large] is the
/// expanded look, otherwise the compact one used once the header collapses.
class HeaderBrand extends StatelessWidget {
  const HeaderBrand({
    super.key,
    required this.title,
    required this.showMark,
    required this.large,
  });

  final String title;
  final bool showMark;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = large
        ? textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          )
        : textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showMark) ...[
          RippleMark(
            size: large
                ? HeaderDimens.markSizeExpanded
                : HeaderDimens.markSizeCollapsed,
          ),
          const SizedBox(width: HeaderDimens.markGap),
        ],
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}
