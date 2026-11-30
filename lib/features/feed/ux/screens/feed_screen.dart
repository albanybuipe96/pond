import 'package:flutter/material.dart';
import 'package:pond/features/feed/platform/repositories/feed_repository.dart';
import 'package:pond/features/feed/ux/screens/feed_view_model.dart';
import 'package:pond/features/feed/ux/widgets/feed_view.dart';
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
      builder: (context, _) => const Scaffold(body: FeedView()),
    );
  }
}
