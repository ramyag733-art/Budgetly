import 'package:budgetly/core/config/app_config.dart';
import 'package:budgetly/core/firebase/firebase_options_dev.dart';
import 'package:budgetly/core/firebase/firebase_options_prod.dart';
import 'package:budgetly/core/firebase/firebase_options_staging.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseInitializer {
  static Future<void> initialize(Environment env) async {
    FirebaseOptions options;
    switch (env) {
      case Environment.dev:
        options = DevFirebaseOptions.currentPlatform;
      case Environment.staging:
        options = StagingFirebaseOptions.currentPlatform;
      case Environment.prod:
        options = ProdFirebaseOptions.currentPlatform;
    }

    // Initialize Firebase SDK
    await Firebase.initializeApp(options: options);

    // Set up App Check with debug support on non-web platforms if debugging
    if (!kIsWeb) {
      await FirebaseAppCheck.instance.activate();
    }
  }
}
