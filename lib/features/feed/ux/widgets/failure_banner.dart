import 'package:flutter/material.dart';
import 'package:pond/core/errors/app_failure.dart';
import 'package:pond/features/feed/ux/resources/dimens.dart';
import 'package:pond/features/feed/ux/resources/strings.dart';

/// Shown over rows that are still on screen when a refresh or load-more fails.
class FailureBanner extends StatelessWidget {
  const FailureBanner({
    super.key,
    required this.failure,
    required this.onRetry,
    required this.onDismiss,
  });

  final AppFailure failure;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.only(left: FeedDimens.pagePadding),
        child: Row(
          children: [
            Icon(Icons.cloud_off_rounded, color: scheme.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                FeedStrings.failure(failure),
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
            TextButton(
              onPressed: onRetry,
              child: const Text(FeedStrings.retry),
            ),
            IconButton(
              tooltip: FeedStrings.dismiss,
              onPressed: onDismiss,
              icon: Icon(Icons.close_rounded, color: scheme.onErrorContainer),
            ),
          ],
        ),
      ),
    );
  }
}
