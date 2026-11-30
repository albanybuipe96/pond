import 'package:flutter/material.dart';
import 'package:pond/features/settings/ux/resources/dimens.dart';
import 'package:pond/features/settings/ux/resources/strings.dart';
import 'package:pond/features/settings/ux/screens/settings_view_model.dart';
import 'package:pond/features/settings/ux/widgets/enum_choice_chips.dart';
import 'package:pond/features/settings/ux/widgets/field_label.dart';
import 'package:pond/features/settings/ux/widgets/section_title.dart';
import 'package:pond/features/shared/platform/models/feed_category.dart';
import 'package:pond/features/shared/platform/models/story_sort.dart';
import 'package:ripple/ripple.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.viewModel});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(SettingsStrings.title)),
      body: ListView(
        padding: const EdgeInsets.all(SettingsDimens.pagePadding),
        children: [
          const SectionTitle(SettingsStrings.appearance),
          const FieldLabel(SettingsStrings.theme),
          Observer<ThemeMode>(
            signal: viewModel.themeMode,
            builder: (context, mode, _) => SegmentedButton<ThemeMode>(
              segments: [
                for (final value in ThemeMode.values)
                  ButtonSegment(
                    value: value,
                    label: Text(SettingsStrings.themeMode(value)),
                  ),
              ],
              selected: {mode},
              onSelectionChanged: (selection) =>
                  viewModel.setThemeMode(selection.first),
            ),
          ),
          Observer<bool>(
            signal: viewModel.compactRows,
            builder: (context, compact, _) => SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(SettingsStrings.compactRows),
              value: compact,
              onChanged: viewModel.setCompactRows,
            ),
          ),
          const SizedBox(height: SettingsDimens.sectionGap),
          const SectionTitle(SettingsStrings.feed),
          const FieldLabel(SettingsStrings.category),
          EnumChoiceChips<FeedCategory>(
            values: FeedCategory.values,
            selected: viewModel.feedCategory,
            labelFor: SettingsStrings.feedCategory,
            onSelected: viewModel.setFeedCategory,
          ),
          const SizedBox(height: SettingsDimens.sectionGap),
          const FieldLabel(SettingsStrings.sort),
          EnumChoiceChips<StorySort>(
            values: StorySort.values,
            selected: viewModel.storySort,
            labelFor: SettingsStrings.storySort,
            onSelected: viewModel.setStorySort,
          ),
          const SizedBox(height: SettingsDimens.sectionGap),
          Observer<bool>(
            signal: viewModel.canReset,
            builder: (context, canReset, _) => FilledButton.tonal(
              onPressed: canReset ? viewModel.resetToDefaults : null,
              child: const Text(SettingsStrings.reset),
            ),
          ),
        ],
      ),
    );
  }
}
