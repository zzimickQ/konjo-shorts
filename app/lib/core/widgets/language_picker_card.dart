import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:konjo_shorts/core/locale/locale_cubit.dart';
import 'package:konjo_shorts/core/theme/app_theme.dart';
import 'package:konjo_shorts/generated/l10n/app_localizations.dart';

/// Card button that opens a language-selection popup. Reflects and switches
/// the app-wide locale through [LocaleCubit].
class LanguagePickerCard extends StatelessWidget {
  const LanguagePickerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = context.watch<LocaleCubit>().state;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _showLanguagePicker(context),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.language_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.settingsLanguage,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      languageNameFor(l10n, locale),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String languageNameFor(AppLocalizations l10n, Locale locale) {
    return switch (locale.languageCode) {
      'am' => l10n.languageAmharic,
      _ => l10n.languageEnglish,
    };
  }

  void _showLanguagePicker(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<LocaleCubit>();
    final current = cubit.state;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      useRootNavigator: false,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  children: [
                    Text(
                      l10n.settingsLanguage,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.settingsLanguageSubtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Divider(color: AppColors.outline, height: 1),
              _LanguageTile(
                name: l10n.languageEnglish,
                code: 'en',
                selected: current.languageCode == 'en',
                onTap: () => _select(context, cubit, 'en'),
              ),
              _LanguageTile(
                name: l10n.languageAmharic,
                code: 'am',
                selected: current.languageCode == 'am',
                onTap: () => _select(context, cubit, 'am'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _select(BuildContext context, LocaleCubit cubit, String code) {
    Navigator.pop(context);
    cubit.setLocale(Locale(code));
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.name,
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        code == 'am' ? Icons.g_translate_rounded : Icons.abc_rounded,
        color: selected ? AppColors.gold : AppColors.textSecondary,
      ),
      title: Text(
        name,
        style: TextStyle(
          color: selected ? AppColors.gold : AppColors.textPrimary,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check_rounded, color: AppColors.gold)
          : null,
      onTap: onTap,
    );
  }
}
