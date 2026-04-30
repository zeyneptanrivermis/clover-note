import 'package:dartz/dartz.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/usecases/usecase.dart';
import 'package:mobile/features/notes/data/models/note_list_item.dart';
import '../entities/search_result_entity.dart';
import '../repositories/i_search_repository.dart';

class SearchNotesUseCase implements UseCase<List<NoteListItem>, SearchQueryParams> {
  final ISearchRepository repository;
  SearchNotesUseCase(this.repository);

  @override
  Future<Either<Failure, List<NoteListItem>>> call(SearchQueryParams params) =>
      repository.searchNotes(params);
}
