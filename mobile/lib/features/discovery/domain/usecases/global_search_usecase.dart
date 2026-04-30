import 'package:dartz/dartz.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/usecases/usecase.dart';
import '../entities/search_result_entity.dart';
import '../repositories/i_search_repository.dart';

class GlobalSearchUseCase implements UseCase<GlobalSearchResultEntity, String> {
  final ISearchRepository repository;
  GlobalSearchUseCase(this.repository);

  @override
  Future<Either<Failure, GlobalSearchResultEntity>> call(String params) =>
      repository.globalSearch(params);
}
