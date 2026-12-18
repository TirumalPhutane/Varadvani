import 'package:material_ui/material_ui.dart';
import 'package:varadvani/core/extensions/extension.dart';
import 'package:varadvani/presentation/widgets/custom_button.dart';

class RetryView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const RetryView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 56,
              color: context.colors.onSurface.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 25),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 100),
              child: CustomButton(
                onPressed: onRetry,
                title: context.l10n.retry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
