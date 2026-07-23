// import 'package:dartz/dartz.dart'; // Requires dartz package

// Abstract class for all usecases
abstract class UseCase<Type, Params> {
  Future<Type> call(Params params);
}

// Usecase without parameters
abstract class NoParamsUseCase<Type> {
  Future<Type> call();
}

// No parameters class
class NoParams {
  const NoParams();
}
