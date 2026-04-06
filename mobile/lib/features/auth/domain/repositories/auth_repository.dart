import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login(String email, String password);
  Future<Either<Failure, UserEntity>> register(String email, String password, String name, String surname, String userName);
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, bool>> hasValidToken();
  Future<Either<Failure, void>> confirmEmail(String userId, String code);
  Future<Either<Failure, String>> forgotPassword(String email);
  Future<Either<Failure, String>> resetPassword(String email, String password, String token);
  Future<Either<Failure, void>> refreshToken();
}








