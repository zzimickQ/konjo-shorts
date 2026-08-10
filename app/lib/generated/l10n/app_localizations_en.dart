// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Konjo Shorts';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Welcome back';

  @override
  String get signUpTitle => 'Create account';

  @override
  String get signUpSubtitle => 'Join Konjo Shorts';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameHint => 'Your display name';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String get signInWithEmail => 'Sign in with email';

  @override
  String get goToSignUp => 'Don\'t have an account? Sign up';

  @override
  String get goToSignIn => 'Already have an account? Sign in';

  @override
  String get signingIn => 'Signing in...';

  @override
  String get signingUp => 'Creating account...';

  @override
  String get homeTitle => 'Home';

  @override
  String homeWelcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get signOut => 'Sign out';

  @override
  String get signingOut => 'Signing out...';

  @override
  String get errorInvalidCredentials => 'Invalid email or password.';

  @override
  String get errorEmailInUse => 'An account with this email already exists.';

  @override
  String get errorWeakPassword => 'Password must be at least 8 characters.';

  @override
  String get errorNetwork =>
      'Could not reach the server. Check your connection.';

  @override
  String get errorUnexpected => 'Something went wrong. Please try again.';

  @override
  String get emailRequired => 'Please enter your email.';

  @override
  String get passwordRequired => 'Please enter your password.';

  @override
  String get nameRequired => 'Please enter your name.';
}
