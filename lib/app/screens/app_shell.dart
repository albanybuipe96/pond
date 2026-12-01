import 'package:flutter/material.dart';
import 'package:pond/app/app_dependencies.dart';
import 'package:pond/app/resources/strings.dart';
import 'package:pond/features/feed/ux/screens/feed_screen.dart';
import 'package:pond/features/search/ux/screens/search_screen.dart';
import 'package:pond/features/settings/ux/screens/settings_screen.dart';
import 'package:ripple/ripple.dart';

/// Bottom navigation over an IndexedStack. Both tabs stay alive, so a
/// category change made in Settings has already reloaded the feed by the
/// time you switch back. Saved and Stress Lab join here later.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.dependencies});

  final AppDependencies dependencies;

  void _openSearch(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SearchScreen(
          repository: dependencies.searchRepository,
          recentSearches: dependencies.recentSearches,
          settings: dependencies.settings,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The selected tab is UI-only state that nothing else reads.
    return Local<int>(
      initial: 0,
      builder: (context, selected, _) => Scaffold(
        body: IndexedStack(
          index: selected.value,
          children: [
            FeedScreen(
              repository: dependencies.feedRepository,
              settings: dependencies.settings,
              onOpenSearch: () => _openSearch(context),
            ),
            SettingsScreen(settings: dependencies.settings),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selected.value,
          onDestinationSelected: (index) => selected.value = index,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.newspaper_outlined),
              selectedIcon: Icon(Icons.newspaper),
              label: AppStrings.tabFeed,
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: AppStrings.tabSettings,
            ),
          ],
        ),
      ),
    );
  }
}
