import 'package:grammar_qa_app/features/auth/domain/repositories/auth_repository.dart';

class SignOutUseCase {
  SignOutUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> call() async => _repository.signOut();
}
