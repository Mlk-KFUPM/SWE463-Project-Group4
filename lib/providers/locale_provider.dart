import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app's language (English or Arabic). The choice is saved on the
/// device, so the app opens in the same language next time.
class LocaleProvider extends ChangeNotifier {
  static const _key = 'languageCode';

  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  /// Reads the saved language. On first launch nothing is saved, so it
  /// uses the phone's language if it is Arabic, otherwise English.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code =
        prefs.getString(_key) ??
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    _locale = Locale(code == 'ar' ? 'ar' : 'en');
    notifyListeners();
  }

  /// Switches the whole app to [locale] and saves it.
  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale.languageCode);
  }
}
