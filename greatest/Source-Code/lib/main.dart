import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool firebaseReady = false;
  String? initError;

  try {
    await Firebase.initializeApp();
    firebaseReady = true;
  } catch (e) {
    initError = e.toString();
  }

  runApp(
    CitizenServicesApp(
      firebaseReady: firebaseReady,
      initError: initError,
    ),
  );
}
