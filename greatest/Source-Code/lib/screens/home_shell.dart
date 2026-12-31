import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../repositories/application_repository.dart';
import '../repositories/auth_repository.dart';
import '../repositories/document_repository.dart';
import '../repositories/service_repository.dart';
import 'applications_screen.dart';
import 'dashboard_screen.dart';
import 'documents_screen.dart';
import 'profile_screen.dart';
import 'services_screen.dart';
import 'settings_screen.dart';
import 'status_summary_screen.dart';

class HomeShell extends StatefulWidget {
  final UserProfile user;
  final AuthRepository authRepository;
  final ServiceRepository serviceRepository;
  final ApplicationRepository applicationRepository;
  final DocumentRepository documentRepository;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  const HomeShell({
    super.key,
    required this.user,
    required this.authRepository,
    required this.serviceRepository,
    required this.applicationRepository,
    required this.documentRepository,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.serviceRepository.seedDefaultServicesIfEmpty().catchError((_) {});
  }

  void _openDocumentsVault() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DocumentsScreen(
          user: widget.user,
          documentRepository: widget.documentRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 840;

    final screens = <Widget>[
      DashboardScreen(
        user: widget.user,
        serviceRepository: widget.serviceRepository,
        applicationRepository: widget.applicationRepository,
        documentRepository: widget.documentRepository,
        onNavigateToServices: () => setState(() => _selectedIndex = 1),
        onNavigateToApplications: () => setState(() => _selectedIndex = 2),
        onNavigateToDocuments: _openDocumentsVault,
      ),
      ServicesScreen(
        user: widget.user,
        serviceRepository: widget.serviceRepository,
        applicationRepository: widget.applicationRepository,
      ),
      ApplicationsScreen(
        user: widget.user,
        applicationRepository: widget.applicationRepository,
      ),
      StatusSummaryScreen(
        user: widget.user,
        applicationRepository: widget.applicationRepository,
        documentRepository: widget.documentRepository,
      ),
      ProfileScreen(
        user: widget.user,
        authRepository: widget.authRepository,
        currentThemeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
      ),
      SettingsScreen(
        currentThemeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
        authRepository: widget.authRepository,
      ),
    ];

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.layers_outlined),
                  selectedIcon: Icon(Icons.layers),
                  label: Text('Projects'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.folder_shared_outlined),
                  selectedIcon: Icon(Icons.folder_shared),
                  label: Text('Records'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.analytics_outlined),
                  selectedIcon: Icon(Icons.analytics),
                  label: Text('Status'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: Text('Profile'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: Text('Settings'),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: IndexedStack(index: _selectedIndex, children: screens),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.layers_outlined),
            selectedIcon: Icon(Icons.layers),
            label: 'Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_shared_outlined),
            selectedIcon: Icon(Icons.folder_shared),
            label: 'Records',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Status',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
