import 'package:budgetly/app/app.dart';
import 'package:budgetly/core/config/app_config.dart';
import 'package:budgetly/core/firebase/firebase_initializer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load Dotenv configs for Staging
  await AppConfig.load(Environment.staging);

  // Initialize Firebase
  await FirebaseInitializer.initialize(Environment.staging);

  runApp(const ProviderScope(child: BudgetlyApp()));
}
