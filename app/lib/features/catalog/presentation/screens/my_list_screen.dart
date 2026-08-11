import 'package:flutter/material.dart';
import 'package:konjo_shorts/core/theme/app_theme.dart';
import 'package:konjo_shorts/generated/l10n/app_localizations.dart';

/// Placeholder "My List" tab until watchlist support lands.
class MyListScreen extends StatelessWidget {
  const MyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabMyList)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.bookmark_rounded,
              color: AppColors.outline,
              size: 56,
            ),
            const SizedBox(height: 12),
            Text(l10n.comingSoon, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
