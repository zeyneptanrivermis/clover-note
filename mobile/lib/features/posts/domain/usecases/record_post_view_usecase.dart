import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_post_repository.dart';

class RecordPostViewUseCase implements UseCase<bool, String> {
  final IPostRepository repository;
  RecordPostViewUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String params) =>
      repository.recordView(params);
}
