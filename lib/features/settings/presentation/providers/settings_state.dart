import 'package:equatable/equatable.dart';
import 'package:budgetly/features/settings/domain/entities/app_settings.dart';

class SettingsState extends Equatable {
  final AppSettings settings;
  final bool isLoading;
  final String?
  backupStatus; // idle | exporting | importing | export_success | import_success | error
  final String? errorMessage;

  const SettingsState({
    required this.settings,
    required this.isLoading,
    this.backupStatus,
    this.errorMessage,
  });

  factory SettingsState.initial() {
    return SettingsState(
      settings: AppSettings.defaultSettings(),
      isLoading: true,
      backupStatus: 'idle',
      errorMessage: null,
    );
  }

  SettingsState copyWith({
    AppSettings? settings,
    bool? isLoading,
    String? backupStatus,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      backupStatus: backupStatus ?? this.backupStatus,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [settings, isLoading, backupStatus, errorMessage];
}
