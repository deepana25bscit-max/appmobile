# Firebase Setup Guide (Android)

1. Install the FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```
2. Configure Firebase inside `greatest/Source-Code`:
   ```bash
   flutterfire configure
   ```
   Or download `google-services.json` from your Firebase Console and place it at:
   `greatest/Source-Code/android/app/google-services.json`
3. Enable the following services in Firebase Console:
   - **Authentication** → Email/Password
   - **Cloud Firestore** → Deploy `firebase/firestore.rules`
   - **Firebase Storage** → Deploy `firebase/storage.rules`
4. Run the app:
   ```bash
   flutter pub get
   flutter run
   ```
