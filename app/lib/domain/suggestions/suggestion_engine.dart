import '../analytics/analytics_engine.dart';
import '../models.dart';

/// Rule-based, explainable suggestions. No external AI or backend: every card
/// states why it appears, which data window produced it and its limits.
///
/// [languageCode] selects Bengali (default) or English templates; habit and
/// category names are localized with the same code.
class SuggestionEngine {
  const SuggestionEngine();

  static const Map<String, String> _categoryEn = <String, String>{
    'ফজরের আমল': 'Fajr amol',
    'যোহর বাদের আমল': 'After Dhuhr',
    'আসর বাদের আমল': 'After Asr',
    'মাগরিব বাদের আমল': 'After Maghrib',
    'ইশা বাদের আমল': 'After Isha',
    'তাহাজ্জুদের আমল': 'Tahajjud',
    'অন্যান্য আমল': 'Other amol',
    'দুআ ও যিকির': 'Dua & dhikr',
    'ঘুম ও সকাল': 'Sleep & morning',
    'শরীর ও স্বাস্থ্য': 'Body & health',
    'পরিবার ও সম্পর্ক': 'Family & relationships',
    'কাজ ও উৎপাদনশীলতা': 'Work & productivity',
    'শেখা ও বই': 'Learning & books',
    'মানসিক প্রশান্তি': 'Peace of mind',
    'দান, সেবা ও কৃতজ্ঞতা': 'Giving & gratitude',
    'স্ক্রিন ও ডিজিটাল ভারসাম্য': 'Screen balance',
    'ব্যক্তিগত পর্যালোচনা': 'Personal review',
  };

  List<Suggestion> build(
    AnalyticsSummary summary, {
    int activeHabitCount = 0,
    String languageCode = 'bn',
  }) {
    final en = languageCode == 'en';
    String conf(String level) => en
        ? switch (level) {
            'high' => 'High',
            'medium' => 'Medium',
            _ => 'Initial',
          }
        : switch (level) {
            'high' => 'উচ্চ',
            'medium' => 'মাঝারি',
            _ => 'প্রাথমিক',
          };
    String cat(String category) =>
        en ? (_categoryEn[category] ?? category) : category;
    final out = <Suggestion>[];
    final window = en
        ? '${formatDay(summary.start)} to ${formatDay(summary.end)}'
        : '${formatDay(summary.start)} থেকে ${formatDay(summary.end)}';

    if (summary.expected == 0) {
      return [
        Suggestion(
          id: 'no-data',
          title: en ? 'Not enough data yet' : 'এখনো যথেষ্ট তথ্য নেই',
          message: en
              ? 'Log your amol for a few more days and suggestions will appear here.'
              : 'অন্তত কয়েক দিন আমল লিখে দেখুন, তখন পরামর্শ দেওয়া যাবে।',
          reason: en
              ? 'No expected amol was found in this period.'
              : 'এই সময়সীমায় কোনো প্রত্যাশিত আমল পাওয়া যায়নি।',
          dataWindow: window,
          confidence: conf('initial'),
          limitations: en
              ? 'No conclusion can be drawn without data.'
              : 'তথ্য ছাড়া কোনো সিদ্ধান্তে পৌঁছানো যায় না।',
        ),
      ];
    }

    final weak =
        summary.habitStats.where((s) => s.expected > 0 && s.rate < 0.4).toList()
          ..sort((a, b) => a.rate.compareTo(b.rate));

    if (weak.isNotEmpty && summary.consistency < 0.6) {
      final worst = weak.first;
      out.add(
        Suggestion(
          id: 'shrink-${worst.habit.id}',
          title: en
              ? 'Start with a smaller version'
              : 'ছোট সংস্করণ দিয়ে শুরু করুন',
          message: en
              ? 'Do “${worst.habit.titleFor(languageCode)}” in its smallest form today — for example just 2 minutes instead of ${worst.habit.targetFor(languageCode)}.'
              : '“${worst.habit.title}” আমলটি আজ সবচেয়ে ছোট রূপে করুন, যেমন ${worst.habit.target} এর বদলে মাত্র ২ মিনিট।',
          reason: en
              ? 'This amol’s completion rate is ${(worst.rate * 100).round()}% and overall consistency is ${(summary.consistency * 100).round()}%.'
              : 'এই আমলের সম্পন্নের হার ${(worst.rate * 100).round()}% এবং সামগ্রিক ধারাবাহিকতা ${(summary.consistency * 100).round()}%।',
          dataWindow: window,
          confidence: conf(summary.totalDays >= 7 ? 'medium' : 'initial'),
          limitations: en
              ? 'The cause is unknown; adapt to your own situation.'
              : 'কারণ জানা যায়নি; নিজের সুবিধা অনুযায়ী পরিবর্তন করুন।',
        ),
      );
    }

    final repeatedMiss = summary.habitStats
        .where((s) => s.expected >= 4 && s.successes == 0)
        .toList();
    if (repeatedMiss.isNotEmpty) {
      final h = repeatedMiss.first;
      out.add(
        Suggestion(
          id: 'experiment-${h.habit.id}',
          title: en
              ? 'Try a different time or place'
              : 'সময় বা পরিবেশ বদলে দেখুন',
          message: en
              ? 'Try “${h.habit.titleFor(languageCode)}” at another time or in another place for a week.'
              : '“${h.habit.title}” এক সপ্তাহ অন্য সময়ে বা অন্য জায়গায় করার চেষ্টা করুন।',
          reason: en
              ? 'Completed 0 of ${h.expected} expected days.'
              : 'প্রত্যাশিত ${h.expected} দিনের মধ্যে একদিনও সম্পন্ন হয়নি।',
          dataWindow: window,
          confidence: conf('medium'),
          limitations: en
              ? 'Time-of-day data is not stored, so this is an experiment, not a conclusion.'
              : 'সময়ের তথ্য সংরক্ষিত নয়, তাই এটি একটি পরীক্ষা, সিদ্ধান্ত নয়।',
        ),
      );
    }

    if (summary.habitStats.isNotEmpty) {
      final best = summary.habitStats.where((s) => s.expected > 0).toList()
        ..sort((a, b) => b.rate.compareTo(a.rate));
      if (best.isNotEmpty && best.first.rate >= 0.8) {
        out.add(
          Suggestion(
            id: 'reinforce-${best.first.habit.id}',
            title: en ? 'Keep what is going well' : 'যা ভালো চলছে তা ধরে রাখুন',
            message: en
                ? '“${best.first.habit.titleFor(languageCode)}” is completed ${(best.first.rate * 100).round()}% — this is your strong base.'
                : '“${best.first.habit.title}” ${(best.first.rate * 100).round()}% সম্পন্ন হয়েছে, এটি আপনার ভরসার জায়গা।',
            reason: en
                ? 'The most consistent amol in this period.'
                : 'এই সময়সীমায় সবচেয়ে বেশি ধারাবাহিক আমল।',
            dataWindow: window,
            confidence: conf('high'),
            limitations: en
                ? 'Only completion rate was considered.'
                : 'শুধু সম্পন্নের হার বিবেচনা করা হয়েছে।',
          ),
        );
      }
    }

    if (activeHabitCount >= 10 || summary.habitStats.length >= 10) {
      out.add(
        Suggestion(
          id: 'reduce-list',
          title: en ? 'Shorten your amol list' : 'আমলের তালিকা ছোট করুন',
          message: en
              ? 'Keep 5–7 amol at a time; pause the rest or make them weekly.'
              : 'একসাথে ৫–৭টি আমল রাখুন; বাকিগুলো বিরতি বা সপ্তাহে একদিন করুন।',
          reason: en
              ? '${summary.habitStats.length} amol are active together.'
              : 'একসাথে ${summary.habitStats.length}টি আমল সক্রিয় আছে।',
          dataWindow: window,
          confidence: conf('initial'),
          limitations: en
              ? 'Your capacity was not estimated.'
              : 'আপনার ক্ষমতা সম্পর্কে অনুমান করা হয়নি।',
        ),
      );
    }

    final negativeWeak = summary.habitStats
        .where((s) => s.habit.isNegative && s.expected > 0 && s.rate < 0.5)
        .toList();
    if (negativeWeak.isNotEmpty) {
      final h = negativeWeak.first;
      out.add(
        Suggestion(
          id: 'replace-${h.habit.id}',
          title: en
              ? 'Replace it with a positive amol'
              : 'বদলে একটি ইতিবাচক আমল দিন',
          message: en
              ? 'Instead of avoiding “${h.habit.titleFor(languageCode)}”, pick a small positive alternative (for example, put the phone away and walk for 5 minutes).'
              : '“${h.habit.title}” এড়ানোর বদলে ছোট একটি বিকল্প আমল বেছে নিন (যেমন ফোন রেখে ৫ মিনিট হাঁটা)।',
          reason: en
              ? 'Avoidance rate is ${(h.rate * 100).round()}% — saying no alone is proving hard.'
              : 'এড়িয়ে চলার হার ${(h.rate * 100).round()}%, শুধু “না” বলা কঠিন হচ্ছে।',
          dataWindow: window,
          confidence: conf('medium'),
          limitations: en
              ? 'No trigger data is available; this is general advice.'
              : 'কোনো ট্রিগার তথ্য নেই; এটি সাধারণ পরামর্শ।',
        ),
      );
    }

    if (summary.totalDays >= 7) {
      final improving = summary.improvement;
      if (improving.abs() >= 0.05) {
        out.add(
          Suggestion(
            id: 'trend',
            title: improving > 0
                ? (en ? 'You are improving' : 'উন্নতির পথে আছেন')
                : (en ? 'Going slowly — ease off' : 'ধীরে চলছে, চাপ কমান'),
            message: improving > 0
                ? (en
                      ? 'Your completion rate rose by ${(improving * 100).round()}% in the later part compared with the start.'
                      : 'শেষের অংশে সম্পন্নের হার শুরুর তুলনায় ${(improving * 100).round()}% বেড়েছে।')
                : (en
                      ? 'Your completion rate fell by ${(improving.abs() * 100).round()}% in the later part compared with the start. Try dropping one amol.'
                      : 'শেষের অংশে সম্পন্নের হার শুরুর তুলনায় ${(improving.abs() * 100).round()}% কমেছে। একটি আমল বাদ দিয়ে দেখুন।'),
            reason: en
                ? 'First third ${(summary.baselineRate * 100).round()}% vs last third ${(summary.currentRate * 100).round()}%.'
                : 'শুরুর তৃতীয়াংশ ${(summary.baselineRate * 100).round()}% বনাম শেষের তৃতীয়াংশ ${(summary.currentRate * 100).round()}%।',
            dataWindow: window,
            confidence: conf('medium'),
            limitations: en
                ? 'Effects of season, illness or a busy period are not visible here.'
                : 'ঋতু, অসুস্থতা বা ব্যস্ততার প্রভাব এখানে দেখা যায় না।',
          ),
        );
      }
    }

    if (summary.categoryStats.length >= 3) {
      final sorted = [...summary.categoryStats]
        ..sort((a, b) => a.rate.compareTo(b.rate));
      final lowest = sorted.first;
      final highest = sorted.last;
      if (highest.rate - lowest.rate >= 0.3) {
        out.add(
          Suggestion(
            id: 'group-challenge',
            title: en ? 'A small group challenge' : 'দলগত চ্যালেঞ্জের ভাবনা',
            message: en
                ? 'Try a one-week mini challenge together in “${cat(lowest.category)}” — “${cat(highest.category)}” is already going well.'
                : '“${lowest.category}” বিভাগে সবাই মিলে এক সপ্তাহের ছোট চ্যালেঞ্জ নিতে পারেন; “${highest.category}” বিভাগটি ইতিমধ্যে ভালো চলছে।',
            reason: en
                ? 'Category rates differ by ${(highest.rate * 100).round()}% − ${(lowest.rate * 100).round()}%.'
                : 'বিভাগভিত্তিক হারে ${(lowest.rate * 100).round()}% থেকে ${(highest.rate * 100).round()}% পার্থক্য।',
            dataWindow: window,
            confidence: conf('initial'),
            limitations: en
                ? 'Personal reasons and differing goals were not considered.'
                : 'ব্যক্তিগত কারণ বা ভিন্ন লক্ষ্য বিবেচনায় নেওয়া হয়নি।',
          ),
        );
      }
    }

    return out;
  }
}
