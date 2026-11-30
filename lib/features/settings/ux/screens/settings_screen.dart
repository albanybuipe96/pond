import 'package:flutter/material.dart';
import 'package:pond/features/settings/ux/resources/dimens.dart';
import 'package:pond/features/settings/ux/resources/icons.dart';
import 'package:pond/features/settings/ux/resources/strings.dart';
import 'package:pond/features/settings/ux/screens/settings_view_model.dart';
import 'package:pond/features/settings/ux/widgets/enum_choice_chips.dart';
import 'package:pond/features/settings/ux/widgets/field_label.dart';
import 'package:pond/features/settings/ux/widgets/settings_card.dart';
import 'package:pond/features/shared/platform/models/feed_category.dart';
import 'package:pond/features/shared/platform/models/story_sort.dart';
import 'package:pond/features/shared/ux/widgets/rounded_tonal_button.dart';
import 'package:ripple/ripple.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.viewModel});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).colorScheme.surfaceContainerLow;
    return Scaffold(
      backgroundColor: background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text(SettingsStrings.title),
            backgroundColor: background,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              SettingsDimens.pagePadding,
              0,
              SettingsDimens.pagePadding,
              SettingsDimens.pageBottom,
            ),
            sliver: SliverList.list(
              children: [
                SettingsCard(
                  icon: SettingsIcons.appearance,
                  title: SettingsStrings.appearance,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel(
                          SettingsStrings.theme,
                          icon: SettingsIcons.theme,
                        ),
                        Observer<ThemeMode>(
                          signal: viewModel.themeMode,
                          builder: (context, mode, _) =>
                              SegmentedButton<ThemeMode>(
                            showSelectedIcon: false,
                            expandedInsets: EdgeInsets.zero,
                            style: SegmentedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: SettingsDimens.segmentPadding,
                              ),
                            ),
                            segments: [
                              for (final value in ThemeMode.values)
                                ButtonSegment(
                                  value: value,
                                  icon: Icon(SettingsIcons.themeMode(value)),
                                  label: Text(SettingsStrings.themeMode(value)),
                                ),
                            ],
                            selected: {mode},
                            onSelectionChanged: (selection) =>
                                viewModel.setThemeMode(selection.first),
                          ),
                        ),
                      ],
                    ),
                    Observer<bool>(
                      signal: viewModel.compactRows,
                      builder: (context, compact, _) => SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(SettingsIcons.compactRows),
                        title: const Text(SettingsStrings.compactRows),
                        subtitle: const Text(SettingsStrings.compactRowsHint),
                        value: compact,
                        onChanged: viewModel.setCompactRows,
                      ),
                    ),
                  ],
                ),
                const Divider(
                  height: SettingsDimens.sectionGap * 2,
                  indent: SettingsDimens.sectionDividerIndent,
                  endIndent: SettingsDimens.sectionDividerIndent,
                ),
                SettingsCard(
                  icon: SettingsIcons.feed,
                  title: SettingsStrings.feed,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel(
                          SettingsStrings.category,
                          icon: SettingsIcons.category,
                        ),
                        EnumChoiceChips<FeedCategory>(
                          values: FeedCategory.values,
                          selected: viewModel.feedCategory,
                          labelFor: SettingsStrings.feedCategory,
                          iconFor: SettingsIcons.feedCategory,
                          onSelected: viewModel.setFeedCategory,
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel(
                          SettingsStrings.sort,
                          icon: SettingsIcons.sort,
                        ),
                        EnumChoiceChips<StorySort>(
                          values: StorySort.values,
                          selected: viewModel.storySort,
                          labelFor: SettingsStrings.storySort,
                          iconFor: SettingsIcons.storySort,
                          onSelected: viewModel.setStorySort,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: SettingsDimens.sectionGap),
                SizedBox(
                  width: double.infinity,
                  child: Observer<bool>(
                    signal: viewModel.canReset,
                    builder: (context, canReset, _) => RoundedTonalButton(
                      label: SettingsStrings.reset,
                      icon: const Icon(SettingsIcons.reset),
                      onPressed: canReset ? viewModel.resetToDefaults : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
