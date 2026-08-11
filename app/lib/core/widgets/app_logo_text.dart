import 'package:flutter/material.dart';
import 'package:konjo_shorts/core/theme/app_theme.dart';
import 'package:konjo_shorts/generated/gen/fonts.gen.dart';
import 'package:konjo_shorts/generated/l10n/app_localizations.dart';

class AppLogoText extends StatelessWidget {
  const AppLogoText({super.key, this.fontSize = 20});
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      fontFamily: FontFamily.comfortaa,
      letterSpacing: 2,
      color: Colors.white,
    );
    final appName = l10n.appTitle.toUpperCase().split(' ');
    return Row(
      mainAxisSize: .min,
      children: [
        Text('${appName[0]} ', style: textStyle),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.magenta, AppColors.primary, AppColors.gold],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ).createShader(bounds),
          child: Text(appName[1], style: textStyle),
        ),
      ],
    );
  }
}
