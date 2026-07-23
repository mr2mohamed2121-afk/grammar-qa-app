import 'package:dartz/dartz.dart';
import 'package:grammar_qa_app/core/errors/exceptions.dart';
import 'package:grammar_qa_app/core/errors/failures.dart';
import 'package:grammar_qa_app/features/settings/data/datasources/settings_remote_source.dart';
import 'package:grammar_qa_app/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._remoteSource);
  final SettingsRemoteSource _remoteSource;

  @override
  Future<Either<Failure, Map<String, dynamic>>> loadSettings(String userId) async {
    try {
      final result = await _remoteSource.loadSettings(userId);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> saveSettings(String userId, Map<String, dynamic> settings) async {
    try {
      await _remoteSource.saveSettings(userId, settings);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
