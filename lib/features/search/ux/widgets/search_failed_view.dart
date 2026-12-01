import 'package:flutter/material.dart';
import 'package:pond/core/errors/app_failure.dart';
import 'package:pond/features/search/ux/resources/strings.dart';
import 'package:pond/features/search/ux/screens/search_view_model.dart';
import 'package:pond/features/search/ux/widgets/search_message.dart';
import 'package:pond/features/shared/ux/widgets/rounded_tonal_button.dart';
import 'package:ripple/ripple.dart';

/// Shown, as a sliver, when a search failed and there is nothing to keep.
class SearchFailedView extends StatelessWidget {
  const SearchFailedView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<SearchViewModel>();
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Observer<AppFailure?>(
        signal: viewModel.failure,
        builder: (context, failure, _) => SearchMessage(
          icon: Icons.cloud_off_rounded,
          title: SearchStrings.loadFailed,
          detail: failure == null ? null : SearchStrings.failure(failure),
          action: RoundedTonalButton(
            onPressed: viewModel.retry,
            label: SearchStrings.retry,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ),
      ),
    );
  }
}
