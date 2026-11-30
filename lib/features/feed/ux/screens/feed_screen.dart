import 'package:flutter/material.dart';
import 'package:pond/features/feed/platform/repositories/feed_repository.dart';
import 'package:pond/features/feed/ux/resources/dimens.dart';
import 'package:pond/features/feed/ux/resources/strings.dart';
import 'package:pond/features/feed/ux/screens/feed_view_model.dart';
import 'package:pond/features/feed/ux/widgets/feed_failed_view.dart';
import 'package:pond/features/feed/ux/widgets/feed_ready_view.dart';
import 'package:pond/features/shared/platform/repositories/app_settings.dart';
import 'package:ripple/ripple.dart';

/// Owns its ViewModel through a ViewModelScope, so the shell only passes
/// dependencies. IndexedStack keeps this alive across tab switches.
class FeedScreen extends StatelessWidget {
  const FeedScreen({
    super.key,
    required this.repository,
    required this.settings,
  });

  final FeedRepository repository;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return ViewModelScope<FeedViewModel>(
      create: () => FeedViewModel(repository: repository, settings: settings),
      builder: (context, viewModel) => Scaffold(
        appBar: AppBar(
          title: const Text(FeedStrings.title),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(FeedDimens.progressHeight),
            child: Observer<bool>(
              signal: viewModel.isRefreshing,
              builder: (context, refreshing, _) => refreshing
                  ? const LinearProgressIndicator(
                      minHeight: FeedDimens.progressHeight,
                    )
                  : const SizedBox(height: FeedDimens.progressHeight),
            ),
          ),
        ),
        body: Observer<FeedStatus>(
          signal: viewModel.status,
          builder: (context, status, _) => switch (status) {
            FeedStatus.loading =>
              const Center(child: CircularProgressIndicator()),
            FeedStatus.failed => FeedFailedView(viewModel: viewModel),
            FeedStatus.ready => FeedReadyView(viewModel: viewModel),
          },
        ),
      ),
    );
  }
}
