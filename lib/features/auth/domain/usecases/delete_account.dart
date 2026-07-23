import 'package:grammar_qa_app/features/auth/domain/repositories/auth_repository.dart';

class DeleteAccountUseCase {
  DeleteAccountUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> call() async => _repository.deleteAccount();
}
