// lib/l10n/app_localizations.dart
import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const _strings = {
    'ar': {
      'app_name': 'المعلم الذكي',
      'app_subtitle': 'مساعدك الذكي في الواجبات',
      'type_question': 'اكتب سؤالك',
      'photo_homework': 'صوّر الواجب',
      'type_desc': 'اطرح أي سؤال دراسي وسأشرحه لك خطوة بخطوة',
      'photo_desc': 'التقط صورة لواجبك وسأحله لك فوراً',
      'ask_question': 'اسأل سؤالاً',
      'hint_text': 'اكتب سؤالك هنا... مثال: كيف أحسب مساحة المثلث؟',
      'take_photo': 'التقط صورة',
      'choose_gallery': 'اختر من المعرض',
      'solve': 'حل الآن ✨',
      'solving': 'جاري الحل...',
      'result': 'الحل',
      'copy': 'نسخ الإجابة',
      'copied': 'تم النسخ!',
      'new_question': 'سؤال جديد',
      'share': 'مشاركة',
      'language': 'اللغة',
      'pro_badge': 'PRO',
      'upgrade_pro': 'ترقية إلى PRO',
      'pro_desc': 'احذف الإعلانات وافتح ميزات متقدمة',
      'error_empty': 'الرجاء كتابة سؤال أولاً',
      'error_api': 'خطأ في الاتصال، حاول مرة أخرى',
      'history': 'السجل',
      'clear_history': 'مسح السجل',
      'no_history': 'لا يوجد سجل بعد',
      'settings': 'الإعدادات',
      'subjects': 'المواضيع',
      'math': 'رياضيات',
      'science': 'علوم',
      'arabic': 'لغة عربية',
      'history_sub': 'تاريخ',
      'other': 'أخرى',
      'subject_label': 'المادة',
      'image_selected': 'تم تحديد الصورة',
      'remove_image': 'حذف الصورة',
      'powered_by': 'مدعوم بـ Google Gemini',
      'step': 'خطوة',
      'greeting': 'أهلاً! كيف يمكنني مساعدتك اليوم؟',
      'daily_limit': 'وصلت للحد اليومي المجاني (10 أسئلة)',
      'upgrade_now': 'ترقية الآن',
      'questions_left': 'أسئلة متبقية',
    },
    'fr': {
      'app_name': 'Al Mou3alim',
      'app_subtitle': 'Ton assistant intelligent pour les devoirs',
      'type_question': 'Taper une question',
      'photo_homework': 'Photographier le devoir',
      'type_desc': 'Pose n\'importe quelle question scolaire et je l\'expliquerai étape par étape',
      'photo_desc': 'Prends une photo de ton devoir et je le résoudrai instantanément',
      'ask_question': 'Poser une question',
      'hint_text': 'Écris ta question ici... Ex: Comment calculer l\'aire d\'un triangle?',
      'take_photo': 'Prendre une photo',
      'choose_gallery': 'Choisir depuis la galerie',
      'solve': 'Résoudre ✨',
      'solving': 'Résolution en cours...',
      'result': 'Résultat',
      'copy': 'Copier la réponse',
      'copied': 'Copié!',
      'new_question': 'Nouvelle question',
      'share': 'Partager',
      'language': 'Langue',
      'pro_badge': 'PRO',
      'upgrade_pro': 'Passer à PRO',
      'pro_desc': 'Supprimez les publicités et débloquez des fonctionnalités avancées',
      'error_empty': 'Veuillez d\'abord écrire une question',
      'error_api': 'Erreur de connexion, réessayez',
      'history': 'Historique',
      'clear_history': 'Effacer l\'historique',
      'no_history': 'Pas encore d\'historique',
      'settings': 'Paramètres',
      'subjects': 'Matières',
      'math': 'Mathématiques',
      'science': 'Sciences',
      'arabic': 'Arabe',
      'history_sub': 'Histoire',
      'other': 'Autre',
      'subject_label': 'Matière',
      'image_selected': 'Image sélectionnée',
      'remove_image': 'Supprimer l\'image',
      'powered_by': 'Propulsé par Google Gemini',
      'step': 'Étape',
      'greeting': 'Bonjour! Comment puis-je t\'aider aujourd\'hui?',
      'daily_limit': 'Limite journalière gratuite atteinte (10 questions)',
      'upgrade_now': 'Améliorer maintenant',
      'questions_left': 'questions restantes',
    },
    'en': {
      'app_name': 'The Smart Teacher',
      'app_subtitle': 'Your intelligent homework assistant',
      'type_question': 'Type a question',
      'photo_homework': 'Photo homework',
      'type_desc': 'Ask any academic question and I\'ll explain it step by step',
      'photo_desc': 'Take a photo of your homework and I\'ll solve it instantly',
      'ask_question': 'Ask a question',
      'hint_text': 'Type your question here... E.g: How to calculate the area of a triangle?',
      'take_photo': 'Take a photo',
      'choose_gallery': 'Choose from gallery',
      'solve': 'Solve Now ✨',
      'solving': 'Solving...',
      'result': 'Result',
      'copy': 'Copy answer',
      'copied': 'Copied!',
      'new_question': 'New question',
      'share': 'Share',
      'language': 'Language',
      'pro_badge': 'PRO',
      'upgrade_pro': 'Upgrade to PRO',
      'pro_desc': 'Remove ads and unlock advanced features',
      'error_empty': 'Please write a question first',
      'error_api': 'Connection error, please try again',
      'history': 'History',
      'clear_history': 'Clear history',
      'no_history': 'No history yet',
      'settings': 'Settings',
      'subjects': 'Subjects',
      'math': 'Mathematics',
      'science': 'Science',
      'arabic': 'Arabic',
      'history_sub': 'History',
      'other': 'Other',
      'subject_label': 'Subject',
      'image_selected': 'Image selected',
      'remove_image': 'Remove image',
      'powered_by': 'Powered by Google Gemini',
      'step': 'Step',
      'greeting': 'Hello! How can I help you today?',
      'daily_limit': 'Free daily limit reached (10 questions)',
      'upgrade_now': 'Upgrade Now',
      'questions_left': 'questions remaining',
    },
  };

  String get(String key) {
    final langCode = locale.languageCode;
    return _strings[langCode]?[key] ?? _strings['en']![key] ?? key;
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['ar', 'fr', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}