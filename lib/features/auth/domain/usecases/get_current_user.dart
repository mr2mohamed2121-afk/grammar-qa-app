import 'package:grammar_qa_app/features/auth/domain/entities/user_entity.dart';
import 'package:grammar_qa_app/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUserUseCase {
  GetCurrentUserUseCase(this._repository);
  final AuthRepository _repository;

  Future<UserEntity?> call() async => _repository.getCurrentUser();
}
