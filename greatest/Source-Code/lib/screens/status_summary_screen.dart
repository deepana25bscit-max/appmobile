import 'package:flutter/material.dart';

import '../models/gov_document.dart';
import '../models/service_application.dart';
import '../models/user_profile.dart';
import '../repositories/application_repository.dart';
import '../repositories/document_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/responsive_center.dart';
import '../widgets/stat_card.dart';

class StatusSummaryScreen extends StatelessWidget {
  final UserProfile user;
  final ApplicationRepository applicationRepository;
  final DocumentRepository documentRepository;

  const StatusSummaryScreen({
    super.key,
    required this.user,
    required this.applicationRepository,
    required this.documentRepository,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Status Summary')),
      body: StreamBuilder<List<ServiceApplication>>(
        stream: applicationRepository.watchUserApplications(user.uid),
        builder: (context, appSnap) {
          final apps = appSnap.data ?? const [];
          final total = apps.length;
          final submitted =
              apps.where((a) => a.status == ApplicationStatus.submitted).length;
          final inReview =
              apps.where((a) => a.status == ApplicationStatus.inReview).length;
          final approved =
              apps.where((a) => a.status == ApplicationStatus.approved).length;
          final rejected =
              apps.where((a) => a.status == ApplicationStatus.rejected).length;

          return StreamBuilder<List<GovDocument>>(
            stream: documentRepository.watchUserDocuments(user.uid),
            builder: (context, docSnap) {
              final docCount = docSnap.data?.length ?? 0;

              return SingleChildScrollView(
                child: ResponsiveCenter(
                  maxWidth: 860,
                  child: AnimatedFadeSlide(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                label: 'Total Records',
                                value: '$total',
                                icon: Icons.summarize_rounded,
                                color: scheme.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: StatCard(
                                label: 'Documents',
                                value: '$docCount',
                                icon: Icons.folder_rounded,
                                color: AppTheme.accentCyan,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                label: 'Submitted',
                                value: '$submitted',
                                icon: Icons.send_rounded,
                                color: Colors.blueAccent,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: StatCard(
                                label: 'In Review',
                                value: '$inReview',
                                icon: Icons.hourglass_top_rounded,
                                color: AppTheme.warningColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                label: 'Approved',
                                value: '$approved',
                                icon: Icons.verified_rounded,
                                color: AppTheme.successColor,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: StatCard(
                                label: 'Rejected',
                                value: '$rejected',
                                icon: Icons.cancel_outlined,
                                color: AppTheme.errorColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Completion Breakdown',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              children: [
                                _ProgressRow(
                                  label: 'Submitted',
                                  count: submitted,
                                  total: total,
                                  color: Colors.blueAccent,
                                ),
                                const SizedBox(height: 14),
                                _ProgressRow(
                                  label: 'In Review',
                                  count: inReview,
                                  total: total,
                                  color: AppTheme.warningColor,
                                ),
                                const SizedBox(height: 14),
                                _ProgressRow(
                                  label: 'Approved',
                                  count: approved,
                                  total: total,
                                  color: AppTheme.successColor,
                                ),
                                const SizedBox(height: 14),
                                _ProgressRow(
                                  label: 'Rejected',
                                  count: rejected,
                                  total: total,
                                  color: AppTheme.errorColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;

  const _ProgressRow({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : count / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(
              '$count / $total',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            color: color,
            backgroundColor: color.withValues(alpha: 0.16),
          ),
        ),
      ],
    );
  }
}
