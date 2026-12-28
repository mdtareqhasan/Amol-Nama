/// Shared value types used by the repository, analytics and sync layers.
library;

enum HabitStatus { done, partial, skipped, missed, undone }

HabitStatus parseStatus(String raw) => HabitStatus.values.firstWhere(
  (e) => e.name == raw,
  orElse: () => HabitStatus.missed,
);

String statusLabel(HabitStatus status, {bool negative = false}) {
  switch (status) {
    case HabitStatus.done:
      return negative ? 'এড়িয়ে চলেছি' : 'সম্পন্ন';
    case HabitStatus.partial:
      return 'আংশিক';
    case HabitStatus.skipped:
      return 'বিরতি';
    case HabitStatus.missed:
      return negative ? 'হয়েছে' : 'হয়নি';
    case HabitStatus.undone:
      return 'ফিরিয়ে নেওয়া';
  }
}

class Habit {
  const Habit({
    required this.id,
    required this.ownerMemberId,
    required this.title,
    required this.category,
    required this.polarity,
    required this.target,
    required this.frequency,
    required this.active,
    required this.sortOrder,
    required this.version,
    required this.createdAt,
    this.titleEn,
    this.targetEn,
  });

  final String id;
  final String ownerMemberId;
  final String title;
  final String category;
  final String polarity;
  final String target;
  final String frequency;
  final bool active;
  final int sortOrder;
  final int version;
  final DateTime createdAt;

  /// English label for catalog amol. Null for user-created amol, which keeps
  /// the same title in both languages.
  final String? titleEn;
  final String? targetEn;

  bool get isNegative => polarity == 'negative';
  bool get isWeekly => frequency == 'weekly';

  /// Display title for the active language, falling back to Bengali.
  String titleFor(String languageCode) =>
      languageCode == 'en' && (titleEn ?? '').isNotEmpty ? titleEn! : title;

  String targetFor(String languageCode) =>
      languageCode == 'en' && (targetEn ?? '').isNotEmpty ? targetEn! : target;

  Habit copyWith({
    String? title,
    String? category,
    String? polarity,
    String? target,
    String? frequency,
    bool? active,
    int? sortOrder,
    int? version,
    String? titleEn,
    String? targetEn,
  }) {
    return Habit(
      id: id,
      ownerMemberId: ownerMemberId,
      title: title ?? this.title,
      category: category ?? this.category,
      polarity: polarity ?? this.polarity,
      target: target ?? this.target,
      frequency: frequency ?? this.frequency,
      active: active ?? this.active,
      sortOrder: sortOrder ?? this.sortOrder,
      version: version ?? this.version,
      createdAt: createdAt,
      titleEn: titleEn ?? this.titleEn,
      targetEn: targetEn ?? this.targetEn,
    );
  }
}

/// The effective state of one habit on one day, resolved from the newest event.
class HabitDayState {
  const HabitDayState({required this.habit, required this.status, this.note, this.value});

  final Habit habit;
  final HabitStatus status;
  final String? note;
  final double? value;

  bool get countsAsSuccess => status == HabitStatus.done;
  bool get countsAsPartial => status == HabitStatus.partial;
  bool get isLogged => status != HabitStatus.missed && status != HabitStatus.undone;
}

class DailyNote {
  const DailyNote({required this.noteId, required this.memberId, required this.date, this.mood, required this.note, required this.version});

  final String noteId;
  final String memberId;
  final String date;
  final String? mood;
  final String note;
  final int version;
}

class Member {
  const Member({
    required this.memberId,
    required this.email,
    required this.displayName,
    required this.role,
    required this.status,
    required this.joinedAt,
    this.removedAt,
  });

  final String memberId;
  final String email;
  final String displayName;
  final String role; // admin | member
  final String status; // active | pending | removed | rejected
  final DateTime joinedAt;
  final DateTime? removedAt;

  bool get isAdmin => role == 'admin';
  bool get isActive => status == 'active';
  bool get isPending => status == 'pending';

  Member copyWith({String? role, String? status, DateTime? removedAt, String? displayName}) => Member(
    memberId: memberId,
    email: email,
    displayName: displayName ?? this.displayName,
    role: role ?? this.role,
    status: status ?? this.status,
    joinedAt: joinedAt,
    removedAt: removedAt ?? this.removedAt,
  );
}

class Invite {
  const Invite({
    required this.inviteId,
    required this.tokenHash,
    required this.createdBy,
    required this.expiresAt,
    required this.maxUses,
    required this.uses,
    required this.status,
  });

  final String inviteId;
  final String tokenHash;
  final String createdBy;
  final DateTime expiresAt;
  final int maxUses;
  final int uses;
  final String status; // active | revoked | expired

  bool get isUsable => status == 'active' && uses < maxUses && expiresAt.isAfter(DateTime.now());
}

class Suggestion {
  const Suggestion({
    required this.id,
    required this.title,
    required this.message,
    required this.reason,
    required this.dataWindow,
    required this.confidence,
    required this.limitations,
  });

  final String id;
  final String title;
  final String message;
  final String reason;
  final String dataWindow;
  final String confidence; // উচ্চ | মাঝারি | প্রাথমিক
  final String limitations;
}

enum ReportKind { weekly, monthly, yearly }

extension ReportKindLabel on ReportKind {
  String get bn => switch (this) {
    ReportKind.weekly => 'সাপ্তাহিক',
    ReportKind.monthly => 'মাসিক',
    ReportKind.yearly => 'বার্ষিক',
  };
}

String formatDay(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

DateTime parseDay(String raw) => DateTime.parse(raw);

DateTime startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);
