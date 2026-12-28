import 'package:flutter/material.dart';

/// Bengali-first labels with an English fallback map for screens that still
/// need a neutral term (for example export filenames).
abstract final class Strings {
  static const Map<String, String> en = <String, String>{
    'app': 'AmolNama',
    'today': 'Today',
    'history': 'History',
    'analytics': 'Analytics',
    'reports': 'Reports',
    'group': 'Group',
    'settings': 'Settings',
  };

  static String t(String key, String bn) => bn;
}

String bnNumber(num value) {
  const digits = '০১২৩৪৫৬৭৮৯';
  return value
      .toString()
      .split('')
      .map((c) => int.tryParse(c) != null ? digits[int.parse(c)] : c)
      .join();
}

String bnPercent(double ratio) => '${bnNumber((ratio * 100).round())}%';

const List<String> bnWeekdaysShort = <String>[
  'রবি',
  'সোম',
  'মঙ্গল',
  'বুধ',
  'বৃহঃ',
  'শুক্র',
  'শনি',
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

String bnDate(DateTime date) =>
    '${bnNumber(date.day)} ${bnMonths[date.month - 1]} ${bnNumber(date.year)}';

IconData iconForCategory(String category) {
  switch (category) {
    case 'ঘুম ও সকাল':
      return Icons.bedtime_outlined;
    case 'আধ্যাত্মিক অনুশীলন':
      return Icons.self_improvement_outlined;
    case 'শরীর ও স্বাস্থ্য':
      return Icons.favorite_outline;
    case 'পরিবার ও সম্পর্ক':
      return Icons.people_outline;
    case 'কাজ ও উৎপাদনশীলতা':
      return Icons.work_outline;
    case 'শেখা ও বই':
      return Icons.menu_book_outlined;
    case 'মানসিক প্রশান্তি':
      return Icons.psychology_outlined;
    case 'দান, সেবা ও কৃতজ্ঞতা':
      return Icons.volunteer_activism_outlined;
    case 'স্ক্রিন ও ডিজিটাল ভারসাম্য':
      return Icons.phonelink_erase_outlined;
    case 'ব্যক্তিগত পর্যালোচনা':
      return Icons.fact_check_outlined;
    default:
      return Icons.check_circle_outline;
  }
}
