import 'package:flutter/material.dart';

import '../models/gov_service.dart';
import '../models/user_profile.dart';
import '../repositories/application_repository.dart';
import '../repositories/service_repository.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_center.dart';
import '../widgets/service_icon.dart';
import 'service_detail_screen.dart';

class ServicesScreen extends StatefulWidget {
  final UserProfile user;
  final ServiceRepository serviceRepository;
  final ApplicationRepository applicationRepository;

  const ServicesScreen({
    super.key,
    required this.user,
    required this.serviceRepository,
    required this.applicationRepository,
  });

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Government Services')),
      body: StreamBuilder<List<GovService>>(
        stream: widget.serviceRepository.watchServices(),
        builder: (context, snapshot) {
          final allServices = snapshot.data ?? GovService.defaultCatalog;
          final categories = <String>{
            'All',
            ...allServices.map((s) => s.category),
          }.toList();

          final query = _searchController.text.trim().toLowerCase();
          final filtered = allServices.where((service) {
            final matchesCategory =
                _selectedCategory == 'All' || service.category == _selectedCategory;
            final matchesQuery = query.isEmpty ||
                service.title.toLowerCase().contains(query) ||
                service.department.toLowerCase().contains(query) ||
                service.category.toLowerCase().contains(query);
            return matchesCategory && matchesQuery;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search services or departments...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 46,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return FilterChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      onSelected: (_) => setState(() => _selectedCategory = category),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No matching services',
                        message:
                            'Try a different search keyword or select another category.',
                      )
                    : SingleChildScrollView(
                        child: ResponsiveCenter(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          child: Column(
                            children: filtered
                                .map(
                                  (service) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Card(
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) => ServiceDetailScreen(
                                                service: service,
                                                user: widget.user,
                                                applicationRepository:
                                                    widget.applicationRepository,
                                              ),
                                            ),
                                          );
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  color: scheme.primaryContainer
                                                      .withValues(alpha: 0.6),
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                ),
                                                child: Icon(
                                                  serviceIconData(service.iconName),
                                                  color: scheme.primary,
                                                ),
                                              ),
                                              const SizedBox(width: 14),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      service.title,
                                                      style: const TextStyle(
                                                        fontWeight: FontWeight.w700,
                                                        fontSize: 16,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      service.department,
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        color: scheme.onSurfaceVariant,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Wrap(
                                                      spacing: 8,
                                                      runSpacing: 6,
                                                      children: [
                                                        _InfoChip(
                                                          icon: Icons.schedule_rounded,
                                                          label: service.processingTime,
                                                        ),
                                                        _InfoChip(
                                                          icon: Icons.payments_outlined,
                                                          label: service.fee == 0
                                                              ? 'Free'
                                                              : '₹${service.fee.toStringAsFixed(0)}',
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const Icon(Icons.chevron_right_rounded),
                                            ],
                                          ),
                                        ),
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

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
