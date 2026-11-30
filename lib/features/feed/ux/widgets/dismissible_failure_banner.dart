import 'package:flutter/widgets.dart';
import 'package:pond/core/errors/app_failure.dart';
import 'package:pond/features/feed/ux/screens/feed_view_model.dart';
import 'package:pond/features/feed/ux/widgets/failure_banner.dart';
import 'package:ripple/ripple.dart';

/// Remembers which failure the user dismissed. A new failure is a new object,
/// so it shows again; the next success clears it from the ViewModel.
class DismissibleFailureBanner extends StatelessWidget {
  const DismissibleFailureBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.of<FeedViewModel>();
    return Local<AppFailure?>(
      initial: null,
      builder: (context, dismissed, _) => Observer<AppFailure?>(
        signal: viewModel.failure,
        builder: (context, failure, _) =>
            failure == null || identical(failure, dismissed.value)
                ? const SizedBox.shrink()
                : FailureBanner(
                    failure: failure,
                    onRetry: viewModel.refresh,
                    onDismiss: () => dismissed.value = failure,
                  ),
      ),
    );
  }
}
