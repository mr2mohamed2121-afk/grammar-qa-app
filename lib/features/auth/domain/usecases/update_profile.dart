import 'package:grammar_qa_app/features/auth/domain/repositories/auth_repository.dart';

class UpdateProfileUseCase {
  UpdateProfileUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> call({String? name, String? photoUrl}) async =>
      _repository.updateProfile(name: name, photoUrl: photoUrl);
}
