import 'package:bloc/bloc.dart';

import '../../data/models/movie.dart';
import '../../data/repositories/movie_repository.dart';

sealed class CatalogState {
  const CatalogState();
}

class CatalogInitial extends CatalogState {
  const CatalogInitial();
}

class CatalogLoading extends CatalogState {
  const CatalogLoading();
}

class CatalogLoaded extends CatalogState {
  const CatalogLoaded(this.movies);

  final List<Movie> movies;
}

class CatalogError extends CatalogState {
  const CatalogError(this.message);

  final String message;
}

class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit(this._repository) : super(const CatalogInitial());

  final MovieRepository _repository;

  Future<void> load() async {
    emit(const CatalogLoading());
    try {
      final movies = await _repository.getMovies();
      emit(CatalogLoaded(movies));
    } catch (_) {
      emit(const CatalogError('Could not load the catalog.'));
    }
  }
}
