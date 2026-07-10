import 'package:budgetly/app/app.dart';
import 'package:budgetly/core/config/app_config.dart';
import 'package:budgetly/core/firebase/firebase_initializer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load Dotenv configs for Production
  await AppConfig.load(Environment.prod);

  // Initialize Firebase
  await FirebaseInitializer.initialize(Environment.prod);

  runApp(const ProviderScope(child: BudgetlyApp()));
}
