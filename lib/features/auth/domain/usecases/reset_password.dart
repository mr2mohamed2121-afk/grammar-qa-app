import 'package:grammar_qa_app/features/auth/domain/repositories/auth_repository.dart';

class ResetPasswordUseCase {
  ResetPasswordUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> call(String email) async => _repository.resetPassword(email);
}
