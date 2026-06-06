import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationState {
  final Locale locale;

  const LocalizationState({required this.locale});
}

class LocalizationCubit extends Cubit<LocalizationState> {
  LocalizationCubit()
      : super(const LocalizationState(locale: Locale('en'))) {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString('language_code') ?? 'en';
    emit(LocalizationState(locale: Locale(langCode)));
  }

  Future<void> setLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale.languageCode);
    emit(LocalizationState(locale: locale));
  }
}

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'Media Downloader',
      'browser': 'Browser',
      'downloads': 'Downloads',
      'settings': 'Settings',
      'bookmarks': 'Bookmarks',
      'history': 'History',
      'search_or_enter_url': 'Search or enter URL',
      'download': 'Download',
      'pause': 'Pause',
      'resume': 'Resume',
      'cancel': 'Cancel',
      'retry': 'Retry',
      'delete': 'Delete',
      'video': 'Video',
      'audio': 'Audio',
      'quality': 'Quality',
      'select_quality': 'Select Quality',
      'downloading': 'Downloading',
      'completed': 'Completed',
      'failed': 'Failed',
      'queued': 'Queued',
      'paused': 'Paused',
      'no_downloads': 'No downloads yet',
      'no_bookmarks': 'No bookmarks yet',
      'no_history': 'No history yet',
      'media_detected': 'Media detected!',
      'tap_to_download': 'Tap to download',
      'language': 'Language',
      'theme': 'Theme',
      'light': 'Light',
      'dark': 'Dark',
      'system': 'System',
      'english': 'English',
      'arabic': 'Arabic',
      'french': 'French',
      'storage_permission': 'Storage permission required',
      'grant_permission': 'Grant Permission',
      'player': 'Player',
      'speed': 'Speed',
      'clear_history': 'Clear History',
      'clear_all': 'Clear All',
      'confirm_delete': 'Confirm Delete',
      'are_you_sure': 'Are you sure?',
      'yes': 'Yes',
      'no': 'No',
      'error_occurred': 'An error occurred',
      'download_started': 'Download started',
      'download_completed': 'Download completed',
      'home': 'Home',
    },
    'ar': {
      'app_title': 'محمل الوسائط',
      'browser': 'المتصفح',
      'downloads': 'التنزيلات',
      'settings': 'الإعدادات',
      'bookmarks': 'الإشارات المرجعية',
      'history': 'السجل',
      'search_or_enter_url': 'بحث أو أدخل رابط',
      'download': 'تنزيل',
      'pause': 'إيقاف مؤقت',
      'resume': 'استئناف',
      'cancel': 'إلغاء',
      'retry': 'إعادة المحاولة',
      'delete': 'حذف',
      'video': 'فيديو',
      'audio': 'صوت',
      'quality': 'الجودة',
      'select_quality': 'اختر الجودة',
      'downloading': 'جاري التنزيل',
      'completed': 'مكتمل',
      'failed': 'فشل',
      'queued': 'في الانتظار',
      'paused': 'متوقف مؤقتاً',
      'no_downloads': 'لا توجد تنزيلات بعد',
      'no_bookmarks': 'لا توجد إشارات مرجعية',
      'no_history': 'لا يوجد سجل',
      'media_detected': 'تم اكتشاف وسائط!',
      'tap_to_download': 'اضغط للتنزيل',
      'language': 'اللغة',
      'theme': 'المظهر',
      'light': 'فاتح',
      'dark': 'داكن',
      'system': 'النظام',
      'english': 'الإنجليزية',
      'arabic': 'العربية',
      'french': 'الفرنسية',
      'storage_permission': 'إذن التخزين مطلوب',
      'grant_permission': 'منح الإذن',
      'player': 'المشغل',
      'speed': 'السرعة',
      'clear_history': 'مسح السجل',
      'clear_all': 'مسح الكل',
      'confirm_delete': 'تأكيد الحذف',
      'are_you_sure': 'هل أنت متأكد؟',
      'yes': 'نعم',
      'no': 'لا',
      'error_occurred': 'حدث خطأ',
      'download_started': 'بدأ التنزيل',
      'download_completed': 'اكتمل التنزيل',
      'home': 'الرئيسية',
    },
    'fr': {
      'app_title': 'Téléchargeur Média',
      'browser': 'Navigateur',
      'downloads': 'Téléchargements',
      'settings': 'Paramètres',
      'bookmarks': 'Signets',
      'history': 'Historique',
      'search_or_enter_url': 'Rechercher ou entrer URL',
      'download': 'Télécharger',
      'pause': 'Pause',
      'resume': 'Reprendre',
      'cancel': 'Annuler',
      'retry': 'Réessayer',
      'delete': 'Supprimer',
      'video': 'Vidéo',
      'audio': 'Audio',
      'quality': 'Qualité',
      'select_quality': 'Sélectionner la qualité',
      'downloading': 'Téléchargement',
      'completed': 'Terminé',
      'failed': 'Échoué',
      'queued': 'En attente',
      'paused': 'En pause',
      'no_downloads': 'Aucun téléchargement',
      'no_bookmarks': 'Aucun signet',
      'no_history': 'Aucun historique',
      'media_detected': 'Média détecté!',
      'tap_to_download': 'Appuyez pour télécharger',
      'language': 'Langue',
      'theme': 'Thème',
      'light': 'Clair',
      'dark': 'Sombre',
      'system': 'Système',
      'english': 'Anglais',
      'arabic': 'Arabe',
      'french': 'Français',
      'storage_permission': 'Permission de stockage requise',
      'grant_permission': 'Accorder la permission',
      'player': 'Lecteur',
      'speed': 'Vitesse',
      'clear_history': "Effacer l'historique",
      'clear_all': 'Tout effacer',
      'confirm_delete': 'Confirmer la suppression',
      'are_you_sure': 'Êtes-vous sûr?',
      'yes': 'Oui',
      'no': 'Non',
      'error_occurred': 'Une erreur est survenue',
      'download_started': 'Téléchargement démarré',
      'download_completed': 'Téléchargement terminé',
      'home': 'Accueil',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']![key] ??
        key;
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar', 'fr'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
