import 'package:flutter/material.dart';
import 'package:pond/features/shared/platform/models/story.dart';
import 'package:pond/features/shared/ux/resources/story_strings.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a story's link in the browser, or says it couldn't.
Future<void> openStory(BuildContext context, Story story) async {
  final url = story.url;
  final uri = url == null ? null : Uri.tryParse(url);
  final opened =
      uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(StoryStrings.cannotOpen)),
    );
  }
}
