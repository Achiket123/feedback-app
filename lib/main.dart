import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'di/injection.dart';
import 'firebase_options.dart';
import 'presentation/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with FlutterFire-generated options. If a platform
  // (e.g. iOS before GoogleService-Info.plist is added) is not configured yet,
  // DefaultFirebaseOptions.currentPlatform throws UnsupportedError — we catch
  // it and run the app in "not configured" mode instead of crashing (see
  // FIREBASE_SETUP.md).
  var firebaseAvailable = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseAvailable = true;
  } catch (_) {
    firebaseAvailable = false;
  }

  await configureDependencies(firebaseAvailable: firebaseAvailable);

  runApp(const FeedbackApp());
}
