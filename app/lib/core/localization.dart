import 'package:flutter/material.dart';

/// Bengali is the default. The chosen language is stored in app settings so it
/// survives a restart and applies to every screen immediately.
const String bengali = 'bn';
const String english = 'en';

bool isEnglish(String languageCode) => languageCode == english;

/// Bengali digits for `bn`, plain Western digits for `en`.
String localizeNumber(num value, String languageCode) {
  final text = value.toString();
  if (!isEnglish(languageCode)) return bnDigits(text);
  return text;
}

String bnDigits(String input) {
  const digits = '০১২৩৪৫৬৭৮৯';
  return input
      .split('')
      .map((c) => int.tryParse(c) != null ? digits[int.parse(c)] : c)
      .join();
}

String localizePercent(double ratio, String languageCode) =>
    '${localizeNumber((ratio * 100).round(), languageCode)}%';

const List<String> bnWeekdaysShort = <String>[
  'রবি',
  'সোম',
  'মঙ্গল',
  'বুধ',
  'বৃহঃ',
  'শুক্র',
  'শনি',
];

const List<String> enWeekdaysShort = <String>[
  'Sun',
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
];

const List<String> bnMonths = <String>[
  'জানুয়ারি',
  'ফেব্রুয়ারি',
  'মার্চ',
  'এপ্রিল',
  'মে',
  'জুন',
  'জুলাই',
  'আগস্ট',
  'সেপ্টেম্বর',
  'অক্টোবর',
  'নভেম্বর',
  'ডিসেম্বর',
];

const List<String> enMonths = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

List<String> weekdaysShortFor(String languageCode) =>
    isEnglish(languageCode) ? enWeekdaysShort : bnWeekdaysShort;

List<String> monthsFor(String languageCode) =>
    isEnglish(languageCode) ? enMonths : bnMonths;

String localizeDate(DateTime date, String languageCode) {
  final months = monthsFor(languageCode);
  final day = localizeNumber(date.day, languageCode);
  return '$day ${months[date.month - 1]} ${localizeNumber(date.year, languageCode)}';
}

/// Default Bengali month label for PDF and report code that always renders
/// Bengali text.
String bengaliDate(DateTime date) =>
    '${bnDigits('${date.day}')} ${bnMonths[date.month - 1]} ${bnDigits('${date.year}')}';

/// Every user-visible label in one place, keyed by a stable id.
abstract final class L10n {
  static const Map<String, String> _en = <String, String>{
    'app.title': 'AmolNama',
    'app.tagline': 'Track Your Deeds, Live a Better Life',
    'nav.home': 'Home',
    'nav.today': 'Today',
    'nav.history': 'History',
    'nav.analytics': 'Analytics',
    'nav.reports': 'Reports',
    'nav.suggestions': 'Insights',
    'nav.group': 'Group',
    'nav.settings': 'Settings',
    'nav.more': 'More',
    'home.greeting': 'Assalamu Alaikum',
    'home.heroTitle': 'Move forward, little by little, every day',
    'home.heroSub': 'Small deeds, consistent progress.',
    'home.todayProgress': "Today's Progress",
    'home.completedOf': 'completed',
    'home.quickActions': 'Quick Actions',
    'home.weekly': 'This Week',
    'home.recent': 'Recent Activity',
    'home.viewAll': 'See All',
    'home.motivation': 'Daily Progress',
    'home.noActivity': 'No activity yet. Log your first amol today.',
    'qa.today': "Today's Amol",
    'qa.quran': 'Quran & Dhikr',
    'qa.history': 'My History',
    'qa.stats': 'Statistics',
    'history.subtitle': 'Your daily progress in one place.',
    'analytics.subtitle': 'See the consistency of your progress.',
    'reports.subtitle': 'Save your amol progress.',
    'suggestions.subtitle': 'Build consistency with small changes.',
    'onboarding.slide1Title': 'Daily Amol',
    'onboarding.slide1Desc': 'Easily track your good deeds every day.',
    'onboarding.slide2Title': 'See Your Progress',
    'onboarding.slide2Desc': 'Analyse daily consistency and improvement.',
    'onboarding.slide3Title': 'Good Deeds Together',
    'onboarding.slide3Desc': 'Track amol as a group with family and friends.',
    'today.title': 'Today',
    'today.salah': 'Salah',
    'today.salahSubtitle': 'Five daily prayers and tahajjud',
    'today.progress': "Today's progress",
    'today.startPrompt': 'Let us begin — one amol is enough',
    'today.allDone': 'All of today’s amol are complete',
    'today.remaining': 'Left to complete',
    'today.donePartialTotal': 'Done • Partial • Total',
    'today.prevDay': 'Previous day',
    'today.nextDay': 'Next day',
    'today.jumpToday': 'Today',
    'today.emptyTitle': 'No amol yet',
    'today.emptyMessage': 'Pick from the ready list or add your own amol.',
    'today.addAmol': 'Add amol',
    'today.addNewAmol': 'New amol',
    'today.mood': 'Today’s reflection',
    'today.moodHint': 'What went well, what got in the way...',
    'today.saveNote': 'Save note',
    'today.saving': 'Saving...',
    'today.noteSaved': 'Note saved',
    'today.habitName': 'Amol name',
    'today.habitNameEn': 'English name (optional)',
    'today.target': 'Target (e.g. 10 minutes)',
    'today.targetEn': 'Target in English (optional)',
    'today.category': 'Category',
    'today.polarityDo': 'Do',
    'today.polarityAvoid': 'Avoid',
    'today.frequencyDaily': 'Every day',
    'today.frequencyWeekly': 'Weekly',
    'today.addButton': 'Add',
    'today.adding': 'Adding...',
    'today.noteLabel': 'Note or reason (optional)',
    'today.cancel': 'Cancel',
    'today.avoidLabel': 'Avoiding',
    'today.dailyLabel': 'Daily',
    'today.weeklyLabel': 'Weekly',
    'status.done': 'Done',
    'status.partial': 'Partial',
    'status.skipped': 'Skipped',
    'status.missed': 'Missed',
    'status.undone': 'Undone',
    'status.doneAvoid': 'Avoided',
    'references.title': 'Amol references',
    'references.subtitle': 'Quran and hadith for every amol',
    'references.search': 'Search amol',
    'references.quran': 'Quran',
    'references.hadith': 'Hadith',
    'references.none': 'No reference added for this amol yet.',
    'references.noResults': 'No amol matched',
    'references.noResultsHint': 'Try a different word from the amol name.',
    'settings.references': 'Amol references (Quran & Hadith)',
    'settings.title': 'Settings',
    'settings.language': 'Language',
    'settings.languageBn': 'বাংলা',
    'settings.languageEn': 'English',
    'settings.languageHint': 'App language for every screen.',
    'settings.google': 'Google connection',
    'settings.googleHint':
        'Personal use needs no login — your data stays on this phone. Connect Google only for groups or backup: your data then lives in your own Google Sheet and Drive.',
    'settings.connected': 'Connected',
    'settings.connectGoogle': 'Connect with Google',
    'settings.disconnect': 'Disconnect',
    'settings.createWorkbook': 'Create new AmolNama',
    'settings.syncNow': 'Sync now',
    'settings.syncIdle': 'Ready',
    'settings.syncRunning': 'Syncing...',
    'settings.syncOffline': 'Offline — will retry later',
    'settings.syncReconnect': 'Reconnect required',
    'settings.syncError': 'Something went wrong',
    'settings.syncStatus': 'Sync status',
    'settings.profile': 'Profile',
    'settings.notSignedIn': 'Not signed in.',
    'settings.admin': 'Admin',
    'settings.member': 'Member',
    'settings.privacy': 'Privacy and content',
    'settings.privateNotes': 'Keep notes private',
    'settings.privateNotesHint':
        'Private notes are not written to the group Sheet.',
    'settings.showSpiritual': 'Show spiritual amol',
    'settings.showSpiritualHint':
        'Salah, Quran and dhikr are completely optional.',
    'settings.groupInfo': 'Group data',
    'settings.groupInfoHint':
        'Members granted edit access to the Sheet can see the raw rows; app filters are not a security boundary.',
    'settings.catalog': 'Starter list',
    'settings.catalogHint':
        'Add the amol from the supplied sheet and the extra starter amol.',
    'settings.importCatalog': 'Add starter amol',
    'settings.workbookNone': 'No Google Sheet connected yet',
    'settings.workbookConnected': 'Google Sheet connected',
    'settings.workbookDemo': 'Demo mode (local copy)',
    'settings.onboarding': 'Onboarding',
    'settings.onboardingHint': 'Show the welcome flow again.',
    'settings.replayOnboarding': 'Show onboarding',
    'settings.about': 'About',
    'settings.aboutHint':
        'AmolNama 1.0 — offline-first daily amol tracker backed by Google Sheets and Drive.',
    'settings.share': 'Share the app',
    'settings.logout': 'Log out',
    'onboarding.hello': 'AmolNama',
    'onboarding.intro':
        'Write down your daily good deeds, see your history, and find your path to improvement.',
    'onboarding.pointStorage':
        'Your data lives in your own Google Sheet and Drive.',
    'onboarding.pointOffline': 'Works without internet and syncs later.',
    'onboarding.pointGroup': 'Use it alone or open a group and invite others.',
    'onboarding.yourName': 'Your name',
    'onboarding.includeSpiritual': 'Add spiritual amol',
    'onboarding.includeSpiritualHint':
        'Salah, Quran, dhikr — completely optional.',
    'onboarding.includeNegative': 'Add avoid-habits',
    'onboarding.includeNegativeHint':
        'For example too much phone use or sleeping late.',
    'onboarding.startOffline': 'Start now (offline)',
    'onboarding.startGoogle': 'Connect Google and start',
    'onboarding.preparing': 'Preparing...',
    'onboarding.language': 'Choose language',
    'history.title': 'Amol History',
    'history.recent': 'Recent entries',
    'history.empty': 'No entries yet.',
    'history.deletedAmol': '(deleted amol)',
    'analytics.title': 'Analytics',
    'reports.title': 'Reports',
    'suggestions.title': 'Suggestions for You',
    'group.title': 'Group',
  };

  static const Map<String, String> _bn = <String, String>{
    'app.title': 'আমলনামা',
    'app.tagline': 'আপনার আমল ট্র্যাক করুন, আরও ভালো জীবন গড়ুন',
    'nav.home': 'হোম',
    'nav.today': 'আজ',
    'nav.history': 'ইতিহাস',
    'nav.analytics': 'বিশ্লেষণ',
    'nav.reports': 'প্রতিবেদন',
    'nav.suggestions': 'পরামর্শ',
    'nav.group': 'দল',
    'nav.settings': 'সেটিংস',
    'nav.more': 'আরও',
    'home.greeting': 'আসসালামু আলাইকুম',
    'home.heroTitle': 'প্রতিদিন একটু একটু করে এগিয়ে চলুন',
    'home.heroSub': 'ছোট আমল, ধারাবাহিক অগ্রগতি।',
    'home.todayProgress': 'আজকের অগ্রগতি',
    'home.completedOf': 'সম্পন্ন',
    'home.quickActions': 'দ্রুত অ্যাকশন',
    'home.weekly': 'এই সপ্তাহ',
    'home.recent': 'সাম্প্রতিক কার্যকলাপ',
    'home.viewAll': 'সব দেখুন',
    'home.motivation': 'আজকের অগ্রগতি',
    'home.noActivity': 'এখনো কোনো কার্যকলাপ নেই। আজই প্রথম আমলটি লিখুন।',
    'qa.today': 'আজকের আমল',
    'qa.quran': 'কুরআন ও যিকির',
    'qa.history': 'আমার ইতিহাস',
    'qa.stats': 'পরিসংখ্যান',
    'history.subtitle': 'আপনার প্রতিদিনের অগ্রগতি এক জায়গায়।',
    'analytics.subtitle': 'আপনার উন্নতির ধারাবাহিকতা দেখুন।',
    'reports.subtitle': 'আপনার আমলের অগ্রগতি সংরক্ষণ করুন।',
    'suggestions.subtitle': 'ছোট পরিবর্তনে আরও ভালো ধারাবাহিকতা তৈরি করুন।',
    'onboarding.slide1Title': 'প্রতিদিনের আমল',
    'onboarding.slide1Desc':
        'আপনার প্রতিদিনের ভালো কাজগুলো সহজেই ট্র্যাক করুন।',
    'onboarding.slide2Title': 'নিজের অগ্রগতি দেখুন',
    'onboarding.slide2Desc': 'প্রতিদিনের ধারাবাহিকতা ও উন্নতি বিশ্লেষণ করুন।',
    'onboarding.slide3Title': 'একসাথে ভালো কাজ',
    'onboarding.slide3Desc':
        'পরিবার ও বন্ধুদের সঙ্গে দলগতভাবে আমল ট্র্যাক করুন।',
    'today.title': 'আজ',
    'today.salah': 'সালাত',
    'today.salahSubtitle': 'পাঁচ ওয়াক্ত নামাজ ও তাহাজ্জুদ',
    'today.progress': 'আজকের অগ্রগতি',
    'today.startPrompt': 'আজ শুরু করি — একটি আমলও যথেষ্ট',
    'today.allDone': 'আজকের সব আমল সম্পন্ন',
    'today.remaining': 'বাকি আছে',
    'today.donePartialTotal': 'সম্পন্ন • আংশিক • মোট',
    'today.prevDay': 'আগের দিন',
    'today.nextDay': 'পরের দিন',
    'today.jumpToday': 'আজ',
    'today.emptyTitle': 'এখনো কোনো আমল নেই',
    'today.emptyMessage':
        'প্রস্তুত তালিকা থেকে বেছে নিন বা নিজের আমল যোগ করুন।',
    'today.addAmol': 'আমল যোগ করুন',
    'today.addNewAmol': 'নতুন আমল',
    'today.mood': 'আজকের অনুভূতি',
    'today.moodHint': 'কী ভালো হলো, কী বাধা হলো...',
    'today.saveNote': 'নোট সংরক্ষণ',
    'today.saving': 'সংরক্ষণ হচ্ছে...',
    'today.noteSaved': 'নোট সংরক্ষিত হয়েছে',
    'today.habitName': 'আমলের নাম',
    'today.habitNameEn': 'ইংরেজি নাম (ঐচ্ছিক)',
    'today.target': 'লক্ষ্য (যেমন ১০ মিনিট)',
    'today.targetEn': 'ইংরেজি লক্ষ্য (ঐচ্ছিক)',
    'today.category': 'বিভাগ',
    'today.polarityDo': 'করা',
    'today.polarityAvoid': 'এড়িয়ে চলা',
    'today.frequencyDaily': 'প্রতিদিন',
    'today.frequencyWeekly': 'সাপ্তাহিক',
    'today.addButton': 'যোগ করুন',
    'today.adding': 'যোগ হচ্ছে...',
    'today.noteLabel': 'নোট বা কারণ (ঐচ্ছিক)',
    'today.cancel': 'বাতিল',
    'today.avoidLabel': 'এড়িয়ে চলা',
    'today.dailyLabel': 'প্রতিদিন',
    'today.weeklyLabel': 'সাপ্তাহিক',
    'status.done': 'সম্পন্ন',
    'status.partial': 'আংশিক',
    'status.skipped': 'বাদ',
    'status.missed': 'বাকি',
    'status.undone': 'ফিরিয়ে নেওয়া',
    'status.doneAvoid': 'এড়ানো হয়েছে',
    'references.title': 'আমলের দলিল',
    'references.subtitle': 'প্রতিটি আমলের কুরআন ও হাদিস',
    'references.search': 'আমল খুঁজুন',
    'references.quran': 'কুরআন',
    'references.hadith': 'হাদিস',
    'references.none': 'এই আমলের জন্য এখনো কোনো দলিল যোগ করা হয়নি।',
    'references.noResults': 'কোনো আমল মেলেনি',
    'references.noResultsHint': 'আমলের নামের অন্য একটি শব্দ দিয়ে চেষ্টা করুন।',
    'settings.references': 'আমলের দলিল (কুরআন ও হাদিস)',
    'settings.title': 'সেটিংস',
    'settings.language': 'ভাষা',
    'settings.languageBn': 'বাংলা',
    'settings.languageEn': 'English',
    'settings.languageHint': 'অ্যাপের সব স্ক্রিনের ভাষা।',
    'settings.google': 'Google সংযোগ',
    'settings.googleHint':
        'ব্যক্তিগত ব্যবহারে কোনো লগইন লাগবে না — ডেটা এই ফোনেই থাকবে। Google সংযোগ করুন শুধু দল বা ব্যাকআপের জন্য: তখন ডেটা আপনার নিজের Google Sheet ও Drive-এ থাকবে।',
    'settings.connected': 'সংযুক্ত',
    'settings.connectGoogle': 'Google দিয়ে সংযোগ',
    'settings.disconnect': 'সংযোগ বিচ্ছিন্ন',
    'settings.createWorkbook': 'নতুন আমলনামা তৈরি',
    'settings.syncNow': 'এখন সিঙ্ক করুন',
    'settings.syncIdle': 'প্রস্তুত',
    'settings.syncRunning': 'সিঙ্ক চলছে...',
    'settings.syncOffline': 'অফলাইন — পরে চেষ্টা হবে',
    'settings.syncReconnect': 'পুনরায় সংযোগ প্রয়োজন',
    'settings.syncError': 'ত্রুটি হয়েছে',
    'settings.syncStatus': 'সিঙ্ক অবস্থা',
    'settings.profile': 'প্রোফাইল',
    'settings.notSignedIn': 'সাইন-ইন করা হয়নি।',
    'settings.admin': 'প্রশাসক',
    'settings.member': 'সদস্য',
    'settings.privacy': 'গোপনীয়তা ও বিষয়বস্তু',
    'settings.privateNotes': 'নোট ব্যক্তিগত রাখুন',
    'settings.privateNotesHint': 'ব্যক্তিগত নোট দলের Sheet-এ লেখা হবে না।',
    'settings.showSpiritual': 'আধ্যাত্মিক আমল দেখান',
    'settings.showSpiritualHint': 'নামাজ, কুরআন ও জিকির সম্পূর্ণ ঐচ্ছিক।',
    'settings.groupInfo': 'দলের তথ্য',
    'settings.groupInfoHint':
        'Sheet-এ সম্পাদনার অনুমতি পাওয়া সদস্য কাঁচা সারি দেখতে পারেন; অ্যাপের ফিল্টার নিরাপত্তা সীমানা নয়।',
    'settings.catalog': 'প্রস্তুত তালিকা',
    'settings.catalogHint': 'শীটের আমল ও অতিরিক্ত প্রস্তুত আমল যোগ করুন।',
    'settings.importCatalog': 'প্রস্তুত আমল যোগ করুন',
    'settings.workbookNone': 'এখনো কোনো Google Sheet সংযুক্ত নেই',
    'settings.workbookConnected': 'Google Sheet সংযুক্ত আছে',
    'settings.workbookDemo': 'ডেমো মোড (স্থানীয় কপি)',
    'settings.onboarding': 'অনবোর্ডিং',
    'settings.onboardingHint': 'স্বাগত স্ক্রিন আবার দেখুন।',
    'settings.replayOnboarding': 'অনবোর্ডিং দেখুন',
    'settings.about': 'অ্যাপ সম্পর্কে',
    'settings.aboutHint':
        'আমলনামা ১.০ — অফলাইন-ফার্স্ট দৈনিক আমল ট্র্যাকার, Google Sheets ও Drive-এ সংরক্ষিত।',
    'settings.share': 'অ্যাপ শেয়ার করুন',
    'settings.logout': 'লগ আউট',
    'onboarding.hello': 'আমলনামা',
    'onboarding.intro':
        'প্রতিদিনের ভালো কাজ লিখে রাখুন, ইতিহাস দেখুন, আর উন্নতির পথ খুঁজে নিন।',
    'onboarding.pointStorage':
        'আপনার ডেটা আপনার নিজের Google Sheet ও Drive-এ থাকে।',
    'onboarding.pointOffline': 'ইন্টারনেট ছাড়াও কাজ করে; পরে সিঙ্ক হয়।',
    'onboarding.pointGroup':
        'একা ব্যবহার করুন বা দল খুলে সবাইকে আমন্ত্রণ জানান।',
    'onboarding.yourName': 'আপনার নাম',
    'onboarding.includeSpiritual': 'আধ্যাত্মিক আমল যোগ করুন',
    'onboarding.includeSpiritualHint': 'নামাজ, কুরআন, জিকির — সম্পূর্ণ ঐচ্ছিক।',
    'onboarding.includeNegative': 'এড়িয়ে চলার আমল যোগ করুন',
    'onboarding.includeNegativeHint':
        'যেমন অতিরিক্ত ফোন ব্যবহার, দেরিতে ঘুমানো।',
    'onboarding.startOffline': 'এখনই শুরু করুন (অফলাইন)',
    'onboarding.startGoogle': 'Google দিয়ে সংযোগ করে শুরু',
    'onboarding.preparing': 'প্রস্তুত হচ্ছে...',
    'onboarding.language': 'ভাষা নির্বাচন করুন',
    'history.title': 'আমলের ইতিহাস',
    'history.recent': 'সাম্প্রতিক এন্ট্রি',
    'history.empty': 'এখনো কোনো এন্ট্রি নেই।',
    'history.deletedAmol': '(মুছে ফেলা আমল)',
    'analytics.title': 'বিশ্লেষণ',
    'reports.title': 'প্রতিবেদন',
    'suggestions.title': 'আপনার জন্য পরামর্শ',
    'group.title': 'দল',
  };

  static String t(String key, String languageCode) =>
      (isEnglish(languageCode) ? _en[key] : _bn[key]) ?? _bn[key] ?? key;
}

/// Reads the current language from an inherited widget so plain widgets can
/// localize without a provider dependency.
class AppLanguage extends InheritedWidget {
  const AppLanguage({
    super.key,
    required this.languageCode,
    required super.child,
  });

  final String languageCode;

  static String of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppLanguage>();
    return scope?.languageCode ?? bengali;
  }

  @override
  bool updateShouldNotify(AppLanguage oldWidget) =>
      oldWidget.languageCode != languageCode;
}

/// `L10n.t` with the language resolved from the widget tree.
String tr(BuildContext context, String key) =>
    L10n.t(key, AppLanguage.of(context));
