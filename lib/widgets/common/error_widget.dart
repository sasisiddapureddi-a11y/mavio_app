import 'package:flutter/material.dart';
import '../../config/theme.dart';

class MavioErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const MavioErrorWidget({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded,
                size: 48, color: MavioColors.textMuted),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(
                color: MavioColors.textSecondary,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              TextButton(
                onPressed: onRetry,
                child: const Text(
                  'Try again',
                  style: TextStyle(color: MavioColors.saffron),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
