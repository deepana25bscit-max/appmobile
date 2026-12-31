import 'package:flutter/material.dart';

import '../models/service_application.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final ApplicationStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (status) {
      ApplicationStatus.submitted => (
          Colors.blue.withValues(alpha: 0.12),
          Colors.blue.shade800,
        ),
      ApplicationStatus.inReview => (
          AppTheme.warningColor.withValues(alpha: 0.14),
          AppTheme.warningColor,
        ),
      ApplicationStatus.approved => (
          AppTheme.successColor.withValues(alpha: 0.14),
          AppTheme.successColor,
        ),
      ApplicationStatus.rejected => (
          AppTheme.errorColor.withValues(alpha: 0.12),
          AppTheme.errorColor,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
