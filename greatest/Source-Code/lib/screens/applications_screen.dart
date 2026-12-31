import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/service_application.dart';
import '../models/user_profile.dart';
import '../repositories/application_repository.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_center.dart';
import '../widgets/status_badge.dart';

class ApplicationsScreen extends StatefulWidget {
  final UserProfile user;
  final ApplicationRepository applicationRepository;

  const ApplicationsScreen({
    super.key,
    required this.user,
    required this.applicationRepository,
  });

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  ApplicationStatus? _filterStatus;

  void _showDetailSheet(BuildContext context, ServiceApplication app) {
    final dateFmt = DateFormat('dd MMM yyyy, hh:mm a');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    app.serviceTitle,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                StatusBadge(status: app.status),
              ],
            ),
            const SizedBox(height: 6),
            Text('Reference ID: ${app.id}'),
            Text('Department: ${app.department}'),
            Text('Submitted: ${dateFmt.format(app.submittedAt)}'),
            Text('Fee: ${app.feePaid == 0 ? "Free" : "₹${app.feePaid.toStringAsFixed(0)}"}'),
            const Divider(height: 24),
            Text('Applicant', style: Theme.of(context).textTheme.titleSmall),
            Text('${app.applicantName} • ${app.applicantPhone}'),
            Text(app.applicantAddress),
            if (app.remarks.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Status Remarks', style: Theme.of(context).textTheme.titleSmall),
              Text(app.remarks),
            ],
            if (app.attachmentNames.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Attachments (${app.attachmentNames.length})',
                  style: Theme.of(context).textTheme.titleSmall),
              ...app.attachmentNames.map((n) => Text('• $n')),
            ],
            if (app.status == ApplicationStatus.submitted) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () async {
                  await widget.applicationRepository.cancelApplication(app.id);
                  if (context.mounted) Navigator.of(context).pop();
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Withdraw Application'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd MMM yyyy');
    return Scaffold(
      appBar: AppBar(title: const Text('My Applications')),
      body: StreamBuilder<List<ServiceApplication>>(
        stream: widget.applicationRepository.watchUserApplications(widget.user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final allApps = snapshot.data ?? const [];
          final filtered = _filterStatus == null
              ? allApps
              : allApps.where((a) => a.status == _filterStatus).toList();

          return Column(
            children: [
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: const Text('All'),
                        selected: _filterStatus == null,
                        onSelected: (_) => setState(() => _filterStatus = null),
                      ),
                    ),
                    ...ApplicationStatus.values.map(
                      (status) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(status.label),
                          selected: _filterStatus == status,
                          onSelected: (_) =>
                              setState(() => _filterStatus = status),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyState(
                        icon: Icons.assignment_outlined,
                        title: 'No applications found',
                        message:
                            'Submitted government service requests will appear here with live status updates.',
                      )
                    : SingleChildScrollView(
                        child: ResponsiveCenter(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          child: Column(
                            children: filtered
                                .map(
                                  (app) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Card(
                                      child: ListTile(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        title: Text(
                                          app.serviceTitle,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        subtitle: Text(
                                          '${app.id}\nSubmitted ${dateFmt.format(app.submittedAt)}',
                                        ),
                                        isThreeLine: true,
                                        trailing: StatusBadge(status: app.status),
                                        onTap: () =>
                                            _showDetailSheet(context, app),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
