import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/firestore_service.dart';
import '../services/biometric_service.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/levels/presentation/bloc/levels_bloc.dart';

final GetIt getIt = GetIt.instance;

Future<void> initDependencies() async {
  // Firebase
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  getIt.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());

  // Services
  getIt.registerLazySingleton<FirestoreService>(() => FirestoreService());
  getIt.registerLazySingleton<BiometricService>(() => BiometricService());

  // BLoCs
  getIt.registerFactory<AuthBloc>(() => AuthBloc());
  getIt.registerFactory<LevelsBloc>(
    () => LevelsBloc(firestoreService: getIt<FirestoreService>()),
  );
}

class BiometricService {
  Future<bool> isAvailable() async {
    // Placeholder for biometric check
    return false;
  }

  Future<bool> authenticate() async {
    // Placeholder for biometric authentication
    return false;
  }
}
