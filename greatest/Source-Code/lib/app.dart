import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'models/user_profile.dart';
import 'repositories/application_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/document_repository.dart';
import 'repositories/service_repository.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

class CitizenServicesApp extends StatefulWidget {
  final bool firebaseReady;
  final String? initError;

  const CitizenServicesApp({
    super.key,
    required this.firebaseReady,
    this.initError,
  });

  @override
  State<CitizenServicesApp> createState() => _CitizenServicesAppState();
}

class _CitizenServicesAppState extends State<CitizenServicesApp> {
  ThemeMode _themeMode = ThemeMode.system;

  late final AuthRepository _authRepository = AuthRepository();
  late final ServiceRepository _serviceRepository = ServiceRepository();
  late final ApplicationRepository _applicationRepository =
      ApplicationRepository();
  late final DocumentRepository _documentRepository = DocumentRepository();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Citizen Services',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: widget.firebaseReady
          ? _buildAuthGate()
          : _FirebaseSetupRequiredScreen(error: widget.initError),
    );
  }

  Widget _buildAuthGate() {
    return StreamBuilder<User?>(
      stream: _authRepository.authStateChanges,
      builder: (context, authSnap) {
        if (authSnap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final firebaseUser = authSnap.data;
        if (firebaseUser == null) {
          return LoginScreen(authRepository: _authRepository);
        }

        return StreamBuilder<UserProfile?>(
          stream: _authRepository.watchUserProfile(firebaseUser.uid),
          builder: (context, profileSnap) {
            final profile = profileSnap.data ??
                UserProfile(
                  uid: firebaseUser.uid,
                  fullName: firebaseUser.displayName ?? 'Citizen',
                  email: firebaseUser.email ?? '',
                  createdAt: DateTime.now(),
                );

            return HomeShell(
              user: profile,
              authRepository: _authRepository,
              serviceRepository: _serviceRepository,
              applicationRepository: _applicationRepository,
              documentRepository: _documentRepository,
              themeMode: _themeMode,
              onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
            );
          },
        );
      },
    );
  }
}

class _FirebaseSetupRequiredScreen extends StatelessWidget {
  final String? error;

  const _FirebaseSetupRequiredScreen({this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  size: 56,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Firebase Configuration Required',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Run `flutterfire configure` inside `greatest/Source-Code` and add `android/app/google-services.json` to connect Firebase Authentication, Cloud Firestore, and Firebase Storage.',
                  textAlign: TextAlign.center,
                ),
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    error!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
