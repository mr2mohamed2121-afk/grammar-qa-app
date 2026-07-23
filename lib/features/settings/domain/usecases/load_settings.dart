import 'package:dartz/dartz.dart';
import 'package:grammar_qa_app/core/errors/failures.dart';
import 'package:grammar_qa_app/features/settings/domain/repositories/settings_repository.dart';

class LoadSettingsUseCase {
  LoadSettingsUseCase(this._repository);
  final SettingsRepository _repository;

  Future<Either<Failure, Map<String, dynamic>>> call(String userId) => _repository.loadSettings(userId);
}
