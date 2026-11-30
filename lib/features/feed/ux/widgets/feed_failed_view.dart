import 'package:flutter/material.dart';
import 'package:pond/core/errors/app_failure.dart';
import 'package:pond/features/feed/ux/resources/dimens.dart';
import 'package:pond/features/feed/ux/resources/strings.dart';
import 'package:pond/features/feed/ux/screens/feed_view_model.dart';
import 'package:pond/features/shared/ux/widgets/rounded_tonal_button.dart';
import 'package:ripple/ripple.dart';

/// Shown when a load failed and there is nothing on screen to keep.
class FeedFailedView extends StatelessWidget {
  const FeedFailedView({super.key, required this.viewModel});

  final FeedViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(FeedDimens.pagePadding),
        child: Observer<AppFailure?>(
          signal: viewModel.failure,
          builder: (context, failure, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 48),
              const SizedBox(height: 12),
              const Text(FeedStrings.loadFailed),
              if (failure != null) Text(FeedStrings.failure(failure)),
              const SizedBox(height: 16),
              RoundedTonalButton(
                onPressed: viewModel.retry,
                label: FeedStrings.retry,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
