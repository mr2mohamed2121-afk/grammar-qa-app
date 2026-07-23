import 'package:dartz/dartz.dart';
import 'package:grammar_qa_app/core/errors/failures.dart';
import 'package:grammar_qa_app/features/settings/domain/repositories/settings_repository.dart';

class SaveSettingsUseCase {
  SaveSettingsUseCase(this._repository);
  final SettingsRepository _repository;

  Future<Either<Failure, void>> call(String userId, Map<String, dynamic> settings) =>
      _repository.saveSettings(userId, settings);
}
