import 'package:bloc/bloc.dart';

import '../../data/models/movie.dart';
import '../../data/repositories/movie_repository.dart';

sealed class MovieDetailState {
  const MovieDetailState();
}

class MovieDetailInitial extends MovieDetailState {
  const MovieDetailInitial();
}

class MovieDetailLoading extends MovieDetailState {
  const MovieDetailLoading();
}

class MovieDetailLoaded extends MovieDetailState {
  const MovieDetailLoaded(this.movie);

  final Movie movie;
}

class MovieDetailPurchasing extends MovieDetailLoaded {
  const MovieDetailPurchasing(super.movie);
}

class MovieDetailError extends MovieDetailState {
  const MovieDetailError(this.message);

  final String message;
}

class MovieDetailCubit extends Cubit<MovieDetailState> {
  MovieDetailCubit(this._repository) : super(const MovieDetailInitial());

  final MovieRepository _repository;

  Future<void> load(String id) async {
    emit(const MovieDetailLoading());
    try {
      final movie = await _repository.getMovie(id);
      emit(MovieDetailLoaded(movie));
    } catch (_) {
      emit(const MovieDetailError('Could not load this short.'));
    }
  }

  Future<bool> purchase() async {
    final current = state;
    if (current is! MovieDetailLoaded) {
      return false;
    }
    emit(MovieDetailPurchasing(current.movie));
    try {
      await _repository.purchase(current.movie.id);
      final movie = await _repository.getMovie(current.movie.id);
      emit(MovieDetailLoaded(movie));
      return true;
    } catch (_) {
      emit(current);
      return false;
    }
  }
}
