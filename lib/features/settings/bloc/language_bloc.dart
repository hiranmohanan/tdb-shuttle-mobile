import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class LanguageSelected {
  const LanguageSelected(this.locale);
  final Locale locale;
}

class LanguageBloc extends Bloc<LanguageSelected, Locale?> {
  static const _key = 'language';

  LanguageBloc(SharedPreferences? preferences)
    : super(_savedLocale(preferences)) {
    on<LanguageSelected>((event, emit) async {
      emit(event.locale);
      await preferences?.setString(_key, event.locale.languageCode);
    });
  }

  static Locale? _savedLocale(SharedPreferences? preferences) {
    final code = preferences?.getString(_key);
    return code == 'en' || code == 'ml' ? Locale(code!) : null;
  }
}
