import 'package:blog_app/core/error/failure.dart';
import 'package:blog_app/core/usecase/usecase.dart';
import 'package:blog_app/core/entities/user.dart';
import 'package:blog_app/features/auth/domain/respository/auth_repository.dart';
import 'package:fpdart/src/either.dart';

class UserSignIn implements Usecase<User, UserSignInParameters> {
  final IAuthRepository authRepository;

  UserSignIn(this.authRepository);
  @override
  Future<Either<Failure, User>> call(UserSignInParameters params) async {
   return await authRepository.signInWithEmailPassword(email:params.email, password:params.password); 
  }
}

class UserSignInParameters {
  final String email;
  final String password;

  UserSignInParameters({required this.email, required this.password});
}
