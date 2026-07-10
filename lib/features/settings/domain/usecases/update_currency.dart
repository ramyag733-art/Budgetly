import '../repositories/settings_repository.dart';

class UpdateCurrency {
  final SettingsRepository _repository;
  const UpdateCurrency(this._repository);

  Future<void> call(String currency) {
    return _repository.updateCurrency(currency);
  }
}
