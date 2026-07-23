import 'package:grammar_qa_app/features/auth/domain/entities/user_entity.dart';
import 'package:grammar_qa_app/features/auth/domain/repositories/auth_repository.dart';

class SignUpParams {
  const SignUpParams({
    required this.email,
    required this.password,
    required this.name,
  });
  final String email;
  final String password;
  final String name;
}

class SignUpUseCase {
  SignUpUseCase(this._repository);
  final AuthRepository _repository;

  Future<UserEntity> call(SignUpParams params) async => _repository.signUp(
        params.email,
        params.password,
        params.name,
      );
}
