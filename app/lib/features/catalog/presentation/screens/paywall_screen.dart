import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:konjo_shorts/core/di/injection.dart';
import 'package:konjo_shorts/core/theme/app_theme.dart';
import 'package:konjo_shorts/core/utils/price_formatter.dart';
import 'package:konjo_shorts/generated/l10n/app_localizations.dart';

import '../../data/models/movie.dart';
import '../../data/repositories/movie_repository.dart';
import '../bloc/movie_detail_cubit.dart';

/// Full-screen gate shown when a user tries to watch a locked episode.
class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key, required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MovieDetailCubit>(
      create: (_) => getIt<MovieDetailCubit>()..load(movie.id),
      child: BlocBuilder<MovieDetailCubit, MovieDetailState>(
        builder: (context, state) {
          final fresh = switch (state) {
            MovieDetailLoaded(:final movie) => movie,
            _ => movie,
          };
          return _PaywallView(
            movie: fresh,
            purchasing: state is MovieDetailPurchasing,
            onUnlock: () async {
              final cubit = context.read<MovieDetailCubit>();
              final ok = await cubit.purchase();
              if (!ok) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text(AppLocalizations.of(context)!.paywallError),
                      backgroundColor: AppColors.red,
                    ),
                  );
                }
                return;
              }
              if (context.mounted) {
                context.pop<Movie>(
                  switch (cubit.state) {
                    MovieDetailLoaded(:final movie) => movie,
                    _ => fresh,
                  },
                );
              }
            },
          );
        },
      ),
    );
  }
}

class _PaywallView extends StatelessWidget {
  const _PaywallView({
    required this.movie,
    required this.purchasing,
    required this.onUnlock,
  });

  final Movie movie;
  final bool purchasing;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final owned = movie.purchased;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: CachedNetworkImage(
              imageUrl:
                  MovieRepository.absoluteMediaUrl(movie.backdropUrl ??
                      movie.posterUrl),
              fit: BoxFit.cover,
              errorWidget: (_, _, _) =>
                  Container(color: AppColors.surfaceHigh),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black54,
                  AppColors.background,
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.close_rounded,
                        color: Colors.white),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          l10n.paywallTagline,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.paywallTitle(movie.title),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.paywallDescription,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.episodesCount(movie.episodeCount),
                        style: const TextStyle(
                          color: AppColors.magenta,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (owned)
                        FilledButton.icon(
                          onPressed: () => context.pop<Movie>(movie),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text(l10n.watchNow),
                        )
                      else
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: purchasing ? null : onUnlock,
                            icon: purchasing
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.lock_open_rounded),
                            label: Text(
                              l10n.paywallButton(formatPrice(movie.price)),
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      if (owned)
                        Text(
                          l10n.paywallUnlocked,
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
