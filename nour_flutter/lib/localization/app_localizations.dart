import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('ar'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const Map<String, Map<String, String>> _translations = {
    'ar': {
      'app_name': 'نور',
      'chat_placeholder': 'اكتب رسالتك هنا...',
      'nour_thinking': 'نور تفكر...',
      'nour_online': 'نور هنا 🌟',
      'send': 'إرسال',
      'videos_title': 'وقت المشاهدة',
      'safe_badge': 'آمن ١٠٠٪',
      'loading_videos': 'نور تبحث عن مقاطع آمنة...',
      'no_videos': 'لا توجد مقاطع في هذه الفئة',
    },
    'en': {
      'app_name': 'Nour',
      'chat_placeholder': 'Type your message...',
      'nour_thinking': 'Nour is thinking...',
      'nour_online': 'Nour is here 🌟',
      'send': 'Send',
      'videos_title': 'Watch Time',
      'safe_badge': '100% Safe',
      'loading_videos': 'Nour is searching for safe videos...',
      'no_videos': 'No videos in this category',
    },
    'fr': {
      'app_name': 'Nour',
      'chat_placeholder': 'Écris ton message...',
      'nour_thinking': 'Nour réfléchit...',
      'nour_online': 'Nour est là 🌟',
      'send': 'Envoyer',
      'videos_title': 'Temps de visionnage',
      'safe_badge': '100% Sûr',
      'loading_videos': 'Nour cherche des vidéos sûres...',
      'no_videos': 'Pas de vidéos dans cette catégorie',
    },
  };

  String translate(String key) {
    final langCode = locale.languageCode;
    return _translations[langCode]?[key] ??
        _translations['ar']?[key] ??
        key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
