import 'package:grammar_qa_app/features/auth/domain/repositories/auth_repository.dart';

class SendEmailVerificationUseCase {
  SendEmailVerificationUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> call() async => _repository.sendEmailVerification();
}
