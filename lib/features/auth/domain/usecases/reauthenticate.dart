import 'package:grammar_qa_app/features/auth/domain/repositories/auth_repository.dart';

class ReauthenticateUseCase {
  ReauthenticateUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> call(String password) async => _repository.reauthenticate(password);
}
