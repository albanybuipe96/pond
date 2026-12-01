import 'package:flutter/material.dart';
import 'package:pond/features/search/ux/resources/dimens.dart';
import 'package:pond/features/search/ux/resources/strings.dart';
import 'package:pond/features/search/ux/screens/search_view_model.dart';
import 'package:ripple/ripple.dart';

/// The search box. Its controller is the ViewModel's TextSignal, so typing
/// starts the debounce and a tapped recent search appears here by itself.
class SearchField extends StatelessWidget {
  const SearchField({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<SearchViewModel>();
    final scheme = Theme.of(context).colorScheme;
    return TextField(
      controller: viewModel.queryController,
      autofocus: true,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => viewModel.submit(),
      decoration: InputDecoration(
        hintText: SearchStrings.hint,
        isDense: true,
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        prefixIcon: const Icon(Icons.search_rounded),
        // Only the clear button rebuilds as the text changes.
        suffixIcon: Observer<String>(
          signal: viewModel.query,
          builder: (context, text, _) => text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: SearchStrings.clearTooltip,
                  onPressed: viewModel.clearQuery,
                  icon: const Icon(Icons.close_rounded),
                ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SearchDimens.fieldRadius),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
