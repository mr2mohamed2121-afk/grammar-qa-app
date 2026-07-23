import 'package:grammar_qa_app/features/auth/data/datasources/auth_local_source.dart';
import 'package:grammar_qa_app/features/auth/data/datasources/auth_remote_source.dart';
import 'package:grammar_qa_app/features/auth/domain/entities/user_entity.dart';
import 'package:grammar_qa_app/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteSource remoteSource,
    required AuthLocalSource localSource,
  })  : _remoteSource = remoteSource,
        _localSource = localSource;

  final AuthRemoteSource _remoteSource;
  final AuthLocalSource _localSource;

  @override
  Stream<UserEntity?> get authStateChanges => _remoteSource.authStateChanges;

  @override
  bool get isEmailVerified => _remoteSource.isEmailVerified;

  @override
  bool get isSignedIn => _remoteSource.isSignedIn;

  @override
  Future<void> deleteAccount() async {
    await _remoteSource.deleteAccount();
    await _localSource.clearUser();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = await _remoteSource.getCurrentUser();
    if (user != null) await _localSource.cacheUser(user);
    return user ?? await _localSource.getCachedUser();
  }

  @override
  Future<void> reauthenticate(String password) => _remoteSource.reauthenticate(password);

  @override
  Future<void> resetPassword(String email) => _remoteSource.resetPassword(email);

  @override
  Future<void> sendEmailVerification() => _remoteSource.sendEmailVerification();

  @override
  Future<UserEntity> signIn(String email, String password) async {
    final user = await _remoteSource.signInWithEmailAndPassword(email, password);
    await _localSource.cacheUser(user);
    return user;
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    final user = await _remoteSource.signInWithGoogle();
    await _localSource.cacheUser(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    await _remoteSource.signOut();
    await _localSource.clearUser();
  }

  @override
  Future<UserEntity> signUp(String email, String password, String name) async {
    final user = await _remoteSource.signUpWithEmailAndPassword(
      email: email,
      password: password,
      name: name,
    );
    await _localSource.cacheUser(user);
    return user;
  }

  @override
  Future<void> updateEmail(String newEmail) => _remoteSource.updateEmail(newEmail);

  @override
  Future<void> updatePassword(String newPassword) => _remoteSource.updatePassword(newPassword);

  @override
  Future<void> updateProfile({String? name, String? photoUrl}) =>
      _remoteSource.updateProfile(name: name, photoUrl: photoUrl);
}
