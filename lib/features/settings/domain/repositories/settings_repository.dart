import 'package:dartz/dartz.dart';
import 'package:grammar_qa_app/core/errors/failures.dart';

abstract class SettingsRepository {
  Future<Either<Failure, Map<String, dynamic>>> loadSettings(String userId);
  Future<Either<Failure, void>> saveSettings(String userId, Map<String, dynamic> settings);
}
