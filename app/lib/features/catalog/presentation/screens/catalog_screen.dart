import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:konjo_shorts/core/theme/app_theme.dart';
import 'package:konjo_shorts/core/widgets/app_logo_text.dart';
import 'package:konjo_shorts/generated/gen/assets.gen.dart';
import 'package:konjo_shorts/generated/l10n/app_localizations.dart';

import '../../data/models/movie.dart';
import '../../data/repositories/movie_repository.dart';
import '../bloc/catalog_cubit.dart';
import '../widgets/movie_poster_card.dart';

/// The cinematic catalog: a featured carousel over a grid of poster art.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CatalogCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (context, state) {
          return switch (state) {
            CatalogLoading() => const _LoadingView(),
            CatalogError() => _ErrorView(
              onRetry: () {
                context.read<CatalogCubit>().load();
              },
            ),
            CatalogLoaded(:final movies) => _CatalogView(movies: movies),
            CatalogInitial() => const SizedBox.shrink(),
          };
        },
      ),
    );
  }
}

class _CatalogView extends StatelessWidget {
  const _CatalogView({required this.movies});

  final List<Movie> movies;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final featured = movies.where((m) => m.featured).toList(growable: false);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor: AppColors.background,
          title: _BrandTitle(),
          actions: [
            IconButton(
              key: const ValueKey('profile_button'),
              tooltip: l10n.profileTitle,
              onPressed: () => context.push('/profile'),
              icon: const Icon(Icons.person_outline_rounded),
            ),
          ],
        ),
        if (featured.isNotEmpty) ...[
          SliverToBoxAdapter(child: _FeaturedHeader(l10n: l10n)),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 340,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: featured.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  return _FeaturedCard(movie: featured[index]);
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
        SliverToBoxAdapter(child: _SectionTitle(title: l10n.catalogAllShorts)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 170,
              mainAxisSpacing: 20,
              crossAxisSpacing: 14,
              childAspectRatio: 0.5,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final movie = movies[index];
              return MoviePosterCard(
                movie: movie,
                onTap: () => context.push('/movie/${movie.id}'),
              );
            }, childCount: movies.length),
          ),
        ),
      ],
    );
  }
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: .center,
      children: [
        Assets.images.konjoLogo.image(width: 40, height: 40),
        const SizedBox(width: 8),
        AppLogoText(fontSize: 16),
      ],
    );
  }
}

class _FeaturedHeader extends StatelessWidget {
  const _FeaturedHeader({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: _SectionTitle(title: l10n.catalogFeatured),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: () => context.push('/movie/${movie.id}'),
      child: Container(
        width: 280,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: MovieRepository.absoluteMediaUrl(
                movie.backdropUrl ?? movie.posterUrl,
              ),
              fit: BoxFit.cover,
              errorWidget: (_, _, _) => Container(color: AppColors.surfaceHigh),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.genreYear(movie.genre, movie.year),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => context.push('/movie/${movie.id}'),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(l10n.watchNow),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.red,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(l10n.catalogError),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}
