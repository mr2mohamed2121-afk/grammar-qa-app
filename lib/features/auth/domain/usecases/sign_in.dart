import 'package:grammar_qa_app/features/auth/domain/entities/user_entity.dart';
import 'package:grammar_qa_app/features/auth/domain/repositories/auth_repository.dart';

class SignInParams {
  const SignInParams({required this.email, required this.password});
  final String email;
  final String password;
}

class SignInUseCase {
  SignInUseCase(this._repository);
  final AuthRepository _repository;

  Future<UserEntity> call(SignInParams params) async => _repository.signIn(params.email, params.password);
}
