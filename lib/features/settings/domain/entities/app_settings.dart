import 'package:equatable/equatable.dart';

class AppSettings extends Equatable {
  final String themeMode; // system | light | dark
  final String currency; // INR | USD | EUR | GBP
  final String language; // en | ta
  final bool remindersEnabled;
  final bool budgetAlertsEnabled;
  final bool goalRemindersEnabled;
  final bool isFirstLaunch;

  const AppSettings({
    required this.themeMode,
    required this.currency,
    required this.language,
    required this.remindersEnabled,
    required this.budgetAlertsEnabled,
    required this.goalRemindersEnabled,
    required this.isFirstLaunch,
  });

  factory AppSettings.defaultSettings() {
    return const AppSettings(
      themeMode: 'system',
      currency: 'USD',
      language: 'en',
      remindersEnabled: true,
      budgetAlertsEnabled: true,
      goalRemindersEnabled: true,
      isFirstLaunch: true,
    );
  }

  AppSettings copyWith({
    String? themeMode,
    String? currency,
    String? language,
    bool? remindersEnabled,
    bool? budgetAlertsEnabled,
    bool? goalRemindersEnabled,
    bool? isFirstLaunch,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      currency: currency ?? this.currency,
      language: language ?? this.language,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      budgetAlertsEnabled: budgetAlertsEnabled ?? this.budgetAlertsEnabled,
      goalRemindersEnabled: goalRemindersEnabled ?? this.goalRemindersEnabled,
      isFirstLaunch: isFirstLaunch ?? this.isFirstLaunch,
    );
  }

  @override
  List<Object?> get props => [
    themeMode,
    currency,
    language,
    remindersEnabled,
    budgetAlertsEnabled,
    goalRemindersEnabled,
    isFirstLaunch,
  ];
}
