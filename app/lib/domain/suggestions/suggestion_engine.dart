import '../analytics/analytics_engine.dart';
import '../models.dart';

/// Rule-based, explainable suggestions. No external AI or backend: every card
/// states why it appears, which data window produced it and its limits.
class SuggestionEngine {
  const SuggestionEngine();

  List<Suggestion> build(AnalyticsSummary summary, {int activeHabitCount = 0}) {
    final out = <Suggestion>[];
    final window = '${formatDay(summary.start)} থেকে ${formatDay(summary.end)}';

    if (summary.expected == 0) {
      return [
        Suggestion(
          id: 'no-data',
          title: 'এখনো যথেষ্ট তথ্য নেই',
          message: 'অন্তত কয়েক দিন আমল লিখে দেখুন, তখন পরামর্শ দেওয়া যাবে।',
          reason: 'এই সময়সীমায় কোনো প্রত্যাশিত আমল পাওয়া যায়নি।',
          dataWindow: window,
          confidence: 'প্রাথমিক',
          limitations: 'তথ্য ছাড়া কোনো সিদ্ধান্তে পৌঁছানো যায় না।',
        ),
      ];
    }

    final weak = summary.habitStats.where((s) => s.expected > 0 && s.rate < 0.4).toList()
      ..sort((a, b) => a.rate.compareTo(b.rate));

    if (weak.isNotEmpty && summary.consistency < 0.6) {
      final worst = weak.first;
      out.add(
        Suggestion(
          id: 'shrink-${worst.habit.id}',
          title: 'ছোট সংস্করণ দিয়ে শুরু করুন',
          message: '“${worst.habit.title}” আমলটি আজ সবচেয়ে ছোট রূপে করুন, যেমন ${worst.habit.target} এর বদলে মাত্র ২ মিনিট।',
          reason: 'এই আমলের সম্পন্নের হার ${(worst.rate * 100).round()}% এবং সামগ্রিক ধারাবাহিকতা ${(summary.consistency * 100).round()}%।',
          dataWindow: window,
          confidence: summary.totalDays >= 7 ? 'মাঝারি' : 'প্রাথমিক',
          limitations: 'কারণ জানা যায়নি; নিজের সুবিধা অনুযায়ী পরিবর্তন করুন।',
        ),
      );
    }

    final repeatedMiss = summary.habitStats.where((s) => s.expected >= 4 && s.successes == 0).toList();
    if (repeatedMiss.isNotEmpty) {
      final h = repeatedMiss.first;
      out.add(
        Suggestion(
          id: 'experiment-${h.habit.id}',
          title: 'সময় বা পরিবেশ বদলে দেখুন',
          message: '“${h.habit.title}” এক সপ্তাহ অন্য সময়ে বা অন্য জায়গায় করার চেষ্টা করুন।',
          reason: 'প্রত্যাশিত ${h.expected} দিনের মধ্যে একদিনও সম্পন্ন হয়নি।',
          dataWindow: window,
          confidence: 'মাঝারি',
          limitations: 'সময়ের তথ্য সংরক্ষিত নয়, তাই এটি একটি পরীক্ষা, সিদ্ধান্ত নয়।',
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
            title: 'যা ভালো চলছে তা ধরে রাখুন',
            message: '“${best.first.habit.title}” ${(best.first.rate * 100).round()}% সম্পন্ন হয়েছে, এটি আপনার ভরসার জায়গা।',
            reason: 'এই সময়সীমায় সবচেয়ে বেশি ধারাবাহিক আমল।',
            dataWindow: window,
            confidence: 'উচ্চ',
            limitations: 'শুধু সম্পন্নের হার বিবেচনা করা হয়েছে।',
          ),
        );
      }
    }

    if (activeHabitCount >= 10 || summary.habitStats.length >= 10) {
      out.add(
        Suggestion(
          id: 'reduce-list',
          title: 'আমলের তালিকা ছোট করুন',
          message: 'একসাথে ৫–৭টি আমল রাখুন; বাকিগুলো বিরতি বা সপ্তাহে একদিন করুন।',
          reason: 'একসাথে ${summary.habitStats.length}টি আমল সক্রিয় আছে।',
          dataWindow: window,
          confidence: 'প্রাথমিক',
          limitations: 'আপনার ক্ষমতা সম্পর্কে অনুমান করা হয়নি।',
        ),
      );
    }

    final negativeWeak = summary.habitStats.where((s) => s.habit.isNegative && s.expected > 0 && s.rate < 0.5).toList();
    if (negativeWeak.isNotEmpty) {
      final h = negativeWeak.first;
      out.add(
        Suggestion(
          id: 'replace-${h.habit.id}',
          title: 'বদলে একটি ইতিবাচক আমল দিন',
          message: '“${h.habit.title}” এড়ানোর বদলে ছোট একটি বিকল্প আমল বেছে নিন (যেমন ফোন রেখে ৫ মিনিট হাঁটা)।',
          reason: 'এড়িয়ে চলার হার ${(h.rate * 100).round()}%, শুধু “না” বলা কঠিন হচ্ছে।',
          dataWindow: window,
          confidence: 'মাঝারি',
          limitations: 'কোনো ট্রিগার তথ্য নেই; এটি সাধারণ পরামর্শ।',
        ),
      );
    }

    if (summary.totalDays >= 7) {
      final improving = summary.improvement;
      if (improving.abs() >= 0.05) {
        out.add(
          Suggestion(
            id: 'trend',
            title: improving > 0 ? 'উন্নতির পথে আছেন' : 'ধীরে চলছে, চাপ কমান',
            message: improving > 0
                ? 'শেষের অংশে সম্পন্নের হার শুরুর তুলনায় ${(improving * 100).round()}% বেড়েছে।'
                : 'শেষের অংশে সম্পন্নের হার শুরুর তুলনায় ${(improving.abs() * 100).round()}% কমেছে। একটি আমল বাদ দিয়ে দেখুন।',
            reason: 'শুরুর তৃতীয়াংশ ${(summary.baselineRate * 100).round()}% বনাম শেষের তৃতীয়াংশ ${(summary.currentRate * 100).round()}%।',
            dataWindow: window,
            confidence: 'মাঝারি',
            limitations: 'ঋতু, অসুস্থতা বা ব্যস্ততার প্রভাব এখানে দেখা যায় না।',
          ),
        );
      }
    }

    if (summary.categoryStats.length >= 3) {
      final sorted = [...summary.categoryStats]..sort((a, b) => a.rate.compareTo(b.rate));
      final lowest = sorted.first;
      final highest = sorted.last;
      if (highest.rate - lowest.rate >= 0.3) {
        out.add(
          Suggestion(
            id: 'group-challenge',
            title: 'দলগত চ্যালেঞ্জের ভাবনা',
            message: '“${lowest.category}” বিভাগে সবাই মিলে এক সপ্তাহের ছোট চ্যালেঞ্জ নিতে পারেন; “${highest.category}” বিভাগটি ইতিমধ্যে ভালো চলছে।',
            reason: 'বিভাগভিত্তিক হারে ${(lowest.rate * 100).round()}% থেকে ${(highest.rate * 100).round()}% পার্থক্য।',
            dataWindow: window,
            confidence: 'প্রাথমিক',
            limitations: 'ব্যক্তিগত কারণ বা ভিন্ন লক্ষ্য বিবেচনায় নেওয়া হয়নি।',
          ),
        );
      }
    }

    return out;
  }
}
