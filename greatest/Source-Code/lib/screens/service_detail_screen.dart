import 'package:flutter/material.dart';

import '../models/gov_service.dart';
import '../models/user_profile.dart';
import '../repositories/application_repository.dart';
import '../widgets/responsive_center.dart';
import '../widgets/service_icon.dart';
import 'apply_service_screen.dart';

class ServiceDetailScreen extends StatelessWidget {
  final GovService service;
  final UserProfile user;
  final ApplicationRepository applicationRepository;

  const ServiceDetailScreen({
    super.key,
    required this.service,
    required this.user,
    required this.applicationRepository,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(service.title)),
      body: SingleChildScrollView(
        child: ResponsiveCenter(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          serviceIconData(service.iconName),
                          color: scheme.primary,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              service.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              service.department,
                              style: TextStyle(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Processing Time', style: TextStyle(fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(
                              service.processingTime,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Service Fee', style: TextStyle(fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(
                              service.fee == 0
                                  ? 'Free'
                                  : '₹${service.fee.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Overview',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(service.description),
              const SizedBox(height: 20),
              Text(
                'Required Documents',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              ...service.requiredDocuments.map(
                (doc) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline, size: 18, color: scheme.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Text(doc)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Eligibility',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              ...service.eligibility.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(Icons.verified_user_outlined, size: 18, color: scheme.secondary),
                      const SizedBox(width: 10),
                      Expanded(child: Text(item)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ApplyServiceScreen(
                        service: service,
                        user: user,
                        applicationRepository: applicationRepository,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.send_rounded),
                label: const Text('Start Application'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
