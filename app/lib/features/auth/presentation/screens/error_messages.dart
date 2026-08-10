import 'package:konjo_shorts/generated/l10n/app_localizations.dart';

import '../bloc/auth_state.dart';

String errorMessageFor(AppLocalizations l10n, AuthErrorCode code) {
  return switch (code) {
    AuthErrorCode.invalidCredentials => l10n.errorInvalidCredentials,
    AuthErrorCode.emailInUse => l10n.errorEmailInUse,
    AuthErrorCode.weakPassword => l10n.errorWeakPassword,
    AuthErrorCode.network => l10n.errorNetwork,
    AuthErrorCode.unexpected => l10n.errorUnexpected,
  };
}
