import 'package:flutter/material.dart';

enum StatusState { success, warning, error }

class StatusCard extends StatelessWidget {
  const StatusCard({
    super.key,
    required this.title,
    required this.message,
    required this.state,
    this.meta,
  });

  final String title;
  final String message;
  final StatusState state;
  final String? meta;

  @override
  Widget build(BuildContext context) {
    final color = _colorForState(context);
    final icon = _iconForState();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(8),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(message, style: Theme.of(context).textTheme.bodyMedium),
                  if (meta != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      meta!,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorForState(BuildContext context) {
    switch (state) {
      case StatusState.success:
        return Colors.green.shade600;
      case StatusState.warning:
        return Colors.orange.shade600;
      case StatusState.error:
        return Theme.of(context).colorScheme.error;
    }
  }

  IconData _iconForState() {
    switch (state) {
      case StatusState.success:
        return Icons.check_circle;
      case StatusState.warning:
        return Icons.warning_amber_rounded;
      case StatusState.error:
        return Icons.error_outline;
    }
  }
}
