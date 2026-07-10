import '../repositories/settings_repository.dart';

class UpdateThemeMode {
  final SettingsRepository _repository;
  const UpdateThemeMode(this._repository);

  Future<void> call(String mode) {
    return _repository.updateThemeMode(mode);
  }
}
