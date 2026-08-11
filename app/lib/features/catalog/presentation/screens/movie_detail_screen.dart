import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:konjo_shorts/core/di/injection.dart';
import 'package:konjo_shorts/core/theme/app_theme.dart';
import 'package:konjo_shorts/generated/l10n/app_localizations.dart';

import '../../data/models/episode.dart';
import '../../data/models/movie.dart';
import '../../data/repositories/movie_repository.dart';
import '../bloc/movie_detail_cubit.dart';
import 'player_screen.dart';

class MovieDetailScreen extends StatelessWidget {
  const MovieDetailScreen({super.key, required this.movieId});

  final String movieId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MovieDetailCubit>(
      create: (_) => getIt<MovieDetailCubit>()..load(movieId),
      child: BlocBuilder<MovieDetailCubit, MovieDetailState>(
        builder: (context, state) {
          return switch (state) {
            MovieDetailLoading() => const _LoadingView(),
            MovieDetailError() => _ErrorView(movieId: movieId),
            MovieDetailLoaded(:final movie) => _DetailView(movie: movie),
            MovieDetailInitial() => const SizedBox.shrink(),
          };
        },
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.movieId});

  final String movieId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: AppColors.red, size: 48),
            const SizedBox(height: 12),
            Text(l10n.catalogError),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () =>
                  context.read<MovieDetailCubit>().load(movieId),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.movie});

  final Movie movie;

  Future<void> _onEpisodeTap(BuildContext context, Episode episode) async {
    final cubit = context.read<MovieDetailCubit>();
    if (episode.unlocked) {
      context.push(
        '/movie/${movie.id}/play',
        extra: PlayerArgs(movie: movie, episode: episode),
      );
      return;
    }
    final freshMovie = await context
        .push<Movie>('/movie/${movie.id}/paywall', extra: movie);
    if (freshMovie == null || !context.mounted) {
      return;
    }
    context.push(
      '/movie/${movie.id}/play',
      extra: PlayerArgs(movie: freshMovie, episode: episode),
    );
    cubit.load(movie.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final episodes = movie.episodes ?? const <Episode>[];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppColors.background,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: MovieRepository.absoluteMediaUrl(
                        movie.backdropUrl ?? movie.posterUrl),
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) =>
                        Container(color: AppColors.surfaceHigh),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.background.withValues(alpha: 0.2),
                          AppColors.background,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: _Header(movie: movie, onPlay: () {
                final first = episodes.firstOrNull;
                if (first != null) {
                  _onEpisodeTap(context, first);
                }
              }),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Text(l10n.episodesLabel,
                  style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.separated(
              itemCount: episodes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final episode = episodes[index];
                return _EpisodeTile(
                  episode: episode,
                  onTap: () => _onEpisodeTap(context, episode),
                );
              },
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.movie, required this.onPlay});

  final Movie movie;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(movie.title,
                      style: Theme.of(context).textTheme.headlineMedium),
                  if (movie.tagline != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      movie.tagline!,
                      style: TextStyle(
                        color: AppColors.gold,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: MovieRepository.absoluteMediaUrl(movie.posterUrl),
                width: 78,
                height: 116,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) =>
                    Container(color: AppColors.surfaceHigh),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _MetaChip(
              icon: Icons.movie_filter_rounded,
              label: l10n.genreYear(movie.genre, movie.year),
            ),
            _MetaChip(
              icon: Icons.star_rounded,
              label: movie.rating.toStringAsFixed(1),
              color: AppColors.gold,
            ),
            _MetaChip(
              icon: Icons.ondemand_video_rounded,
              label: l10n.episodesCount(movie.episodeCount),
            ),
            if (movie.purchased)
              _MetaChip(
                icon: Icons.check_circle_rounded,
                label: l10n.purchasedBadge,
                color: AppColors.gold,
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(movie.description, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onPlay,
            icon: const Icon(Icons.play_arrow_rounded, size: 28),
            label: Text(l10n.watchNow),
          ),
        ),
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    this.color = AppColors.textSecondary,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({required this.episode, required this.onTap});

  final Episode episode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final badge = episode.isFree
        ? (l10n.freeEpisode, AppColors.gold, Icons.volunteer_activism_rounded)
        : episode.unlocked
            ? (l10n.episodeNumber(episode.number), AppColors.primary,
                Icons.play_arrow_rounded)
            : (l10n.lockedEpisode, AppColors.textSecondary, Icons.lock_rounded);

    return Material(
      key: ValueKey('episode_${episode.number}'),
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: episode.unlocked
                      ? AppColors.primary.withValues(alpha: 0.18)
                      : AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  episode.unlocked
                      ? Icons.play_arrow_rounded
                      : Icons.lock_rounded,
                  color: episode.unlocked
                      ? AppColors.magenta
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.episodeNumber(episode.number),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      episode.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badge.$2.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge.$1,
                      style: TextStyle(
                        color: badge.$2,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${episode.duration}s',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
