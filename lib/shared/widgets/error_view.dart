import 'package:flutter_starter_kit/l10n/l10n.dart';
import 'package:flutter_starter_kit/shared/extensions/error_message.dart';
import 'package:material_ui/material_ui.dart';

class ErrorView extends StatelessWidget {
  const new({required this.error, this.onRetry, super.key});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            Text(
              error.toMessage(context.l10n),
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null)
              FilledButton(onPressed: onRetry, child: Text(context.l10n.retry)),
          ],
        ),
      ),
    );
  }
}
