import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'locale_storage.dart';

/// Drives the app-wide `Locale` for `MaterialApp`, persisting the user's
/// language preference between launches.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._storage) : super(const Locale('en'));

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('am'),
  ];

  final LocaleStorage _storage;

  /// Restores the persisted language, if any, on startup.
  Future<void> initialize() async {
    final code = await _storage.read();
    if (code != null && isSupported(code)) {
      emit(Locale(code));
    }
  }

  /// Switches the app language and persists the preference.
  Future<void> setLocale(Locale locale) async {
    if (locale == state) {
      return;
    }
    emit(locale);
    await _storage.write(locale.languageCode);
  }

  static bool isSupported(String languageCode) => supportedLocales.any(
    (locale) => locale.languageCode == languageCode,
  );
}
