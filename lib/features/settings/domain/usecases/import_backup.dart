import '../repositories/settings_repository.dart';

class ImportBackup {
  final SettingsRepository _repository;
  const ImportBackup(this._repository);

  Future<bool> call(String jsonContent) {
    return _repository.importBackup(jsonContent);
  }
}
