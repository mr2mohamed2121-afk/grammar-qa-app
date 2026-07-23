import 'package:grammar_qa_app/features/auth/domain/repositories/auth_repository.dart';

class UpdateEmailUseCase {
  UpdateEmailUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> call(String newEmail) async => _repository.updateEmail(newEmail);
}
