import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/gov_document.dart';
import '../models/gov_service.dart';
import '../models/service_application.dart';
import '../models/user_profile.dart';
import '../repositories/application_repository.dart';
import '../repositories/document_repository.dart';
import '../repositories/service_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/responsive_center.dart';
import '../widgets/service_icon.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_badge.dart';
import 'service_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  final UserProfile user;
  final ServiceRepository serviceRepository;
  final ApplicationRepository applicationRepository;
  final DocumentRepository documentRepository;
  final VoidCallback onNavigateToServices;
  final VoidCallback onNavigateToApplications;
  final VoidCallback onNavigateToDocuments;

  const DashboardScreen({
    super.key,
    required this.user,
    required this.serviceRepository,
    required this.applicationRepository,
    required this.documentRepository,
    required this.onNavigateToServices,
    required this.onNavigateToApplications,
    required this.onNavigateToDocuments,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dateFmt = DateFormat('dd MMM yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${user.fullName.split(' ').first}',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              'Citizen Services Portal',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Services Catalog',
            onPressed: onNavigateToServices,
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ResponsiveCenter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Banner
              AnimatedFadeSlide(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: AppTheme.heroGradient,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.35),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Access Public Services Anytime',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Apply for certificates, track real-time status, and securely store official documents.',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: onNavigateToServices,
                          icon: const Icon(Icons.apps_rounded),
                          label: const Text('Explore Services'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 42),
                            backgroundColor: Colors.white,
                            foregroundColor: scheme.primary,
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: onNavigateToDocuments,
                          icon: const Icon(Icons.upload_file_rounded),
                          label: const Text('Document Vault'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 42),
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ),
              const SizedBox(height: 20),

              // Live Summary Stats
              StreamBuilder<List<ServiceApplication>>(
                stream: applicationRepository.watchUserApplications(user.uid),
                builder: (context, appSnap) {
                  final apps = appSnap.data ?? const [];
                  final activeCount = apps
                      .where((a) =>
                          a.status == ApplicationStatus.submitted ||
                          a.status == ApplicationStatus.inReview)
                      .length;
                  final approvedCount = apps
                      .where((a) => a.status == ApplicationStatus.approved)
                      .length;

                  return StreamBuilder<List<GovDocument>>(
                    stream: documentRepository.watchUserDocuments(user.uid),
                    builder: (context, docSnap) {
                      final docCount = docSnap.data?.length ?? 0;
                      return Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              label: 'Active',
                              value: '$activeCount',
                              icon: Icons.pending_actions_rounded,
                              color: AppTheme.warningColor,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: StatCard(
                              label: 'Approved',
                              value: '$approvedCount',
                              icon: Icons.verified_rounded,
                              color: AppTheme.successColor,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: StatCard(
                              label: 'Documents',
                              value: '$docCount',
                              icon: Icons.folder_shared_rounded,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 24),

              // Popular Services
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Popular Services',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  TextButton(
                    onPressed: onNavigateToServices,
                    child: const Text('View all'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              StreamBuilder<List<GovService>>(
                stream: serviceRepository.watchServices(),
                builder: (context, snapshot) {
                  final services = (snapshot.data ?? GovService.defaultCatalog)
                      .take(4)
                      .toList();
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: services.length,
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 260,
                      mainAxisExtent: 124,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemBuilder: (context, index) {
                      final service = services[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ServiceDetailScreen(
                                  service: service,
                                  user: user,
                                  applicationRepository: applicationRepository,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(
                                  serviceIconData(service.iconName),
                                  color: scheme.primary,
                                  size: 28,
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      service.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      service.category,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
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
              const SizedBox(height: 24),

              // Recent Applications
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Applications',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  TextButton(
                    onPressed: onNavigateToApplications,
                    child: const Text('Track all'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              StreamBuilder<List<ServiceApplication>>(
                stream: applicationRepository.watchUserApplications(user.uid),
                builder: (context, snapshot) {
                  final apps = (snapshot.data ?? const []).take(3).toList();
                  if (apps.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: scheme.primary),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'No applications yet. Browse services to submit your first request.',
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: apps
                        .map(
                          (app) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      scheme.primaryContainer.withValues(alpha: 0.7),
                                  child: Icon(
                                    Icons.description_outlined,
                                    color: scheme.primary,
                                  ),
                                ),
                                title: Text(
                                  app.serviceTitle,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                subtitle: Text(
                                  '${app.id} • ${dateFmt.format(app.submittedAt)}',
                                ),
                                trailing: StatusBadge(status: app.status),
                                onTap: onNavigateToApplications,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
