import 'package:flutter/material.dart';
import 'package:pond/features/search/platform/datasource/persistence/recent_searches.dart';
import 'package:pond/features/search/platform/repositories/search_repository.dart';
import 'package:pond/features/search/ux/screens/search_view_model.dart';
import 'package:pond/features/search/ux/widgets/search_view.dart';
import 'package:pond/features/shared/platform/repositories/app_settings.dart';
import 'package:ripple/ripple.dart';

/// A pushed route. The ViewModel lives exactly as long as the route, so
/// closing the screen drops the query and the results.
class SearchScreen extends StatelessWidget {
  const SearchScreen({
    super.key,
    required this.repository,
    required this.recentSearches,
    required this.settings,
  });

  final SearchRepository repository;
  final RecentSearches recentSearches;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return ViewModelScope<SearchViewModel>(
      create: () => SearchViewModel(
        repository: repository,
        recentSearches: recentSearches,
        settings: settings,
      ),
      builder: (context, _) => const Scaffold(body: SearchView()),
    );
  }
}
