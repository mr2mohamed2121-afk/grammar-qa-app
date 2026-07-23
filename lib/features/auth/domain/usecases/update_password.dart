import 'package:grammar_qa_app/features/auth/domain/repositories/auth_repository.dart';

class UpdatePasswordUseCase {
  UpdatePasswordUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> call(String newPassword) async => _repository.updatePassword(newPassword);
}
