/// Workbook schema shared by personal and group notebooks. Column order is
/// part of the contract: rows are written positionally and read back by header
/// name, so a new column must always be appended at the end.
class SheetTabs {
  static const String meta = 'Meta';
  static const String members = 'Members';
  static const String invites = 'Invites';
  static const String habits = 'Habits';
  static const String habitLogs = 'HabitLogs';
  static const String dailyNotes = 'DailyNotes';
  static const String goals = 'Goals';
  static const String settings = 'Settings';
  static const String auditLog = 'AuditLog';

  static const int schemaVersion = 1;

  static const Map<String, List<String>> headers = <String, List<String>>{
    meta: <String>[
      'schemaVersion',
      'appVersion',
      'locale',
      'ownerEmail',
      'mode',
      'createdAt',
      'updatedAt',
    ],
    members: <String>[
      'memberId',
      'email',
      'displayName',
      'role',
      'status',
      'joinedAt',
      'removedAt',
    ],
    invites: <String>[
      'inviteId',
      'tokenHash',
      'createdBy',
      'expiresAt',
      'maxUses',
      'uses',
      'status',
    ],
    habits: <String>[
      'habitId',
      'ownerMemberId',
      'title',
      'category',
      'polarity',
      'target',
      'frequency',
      'active',
      'sortOrder',
      'version',
      'createdAt',
      // Appended at the end (schema contract): bilingual labels. Workbooks
      // created before these columns existed read back as empty -> null.
      'titleEn',
      'targetEn',
    ],
    habitLogs: <String>[
      'eventId',
      'habitId',
      'memberId',
      'date',
      'status',
      'value',
      'note',
      'clientTime',
      'syncedAt',
    ],
    dailyNotes: <String>[
      'noteId',
      'memberId',
      'date',
      'mood',
      'note',
      'version',
      'clientTime',
    ],
    goals: <String>[
      'goalId',
      'memberId',
      'habitId',
      'startDate',
      'endDate',
      'targetRate',
      'status',
    ],
    settings: <String>['memberId', 'key', 'value', 'version'],
    auditLog: <String>[
      'auditId',
      'actorMemberId',
      'action',
      'entityId',
      'timestamp',
      'details',
    ],
  };

  static List<String> get tabNames => headers.keys.toList();

  /// Maps a queue entity type to the tab it is written to.
  static String tabForEntity(String entityType) {
    switch (entityType) {
      case 'habit':
        return habits;
      case 'habitLog':
        return habitLogs;
      case 'dailyNote':
        return dailyNotes;
      case 'member':
        return members;
      case 'invite':
        return invites;
      case 'goal':
        return goals;
      case 'setting':
        return settings;
      case 'audit':
        return auditLog;
      default:
        throw ArgumentError('Unknown entity type: $entityType');
    }
  }

  /// Column whose values identify a row, used for idempotent re-appends and for
  /// conflict resolution by version.
  static String keyColumn(String tab) => switch (tab) {
    habits => 'habitId',
    habitLogs => 'eventId',
    dailyNotes => 'noteId',
    members => 'memberId',
    invites => 'inviteId',
    goals => 'goalId',
    auditLog => 'auditId',
    _ => 'key',
  };

  static int keyIndex(String tab) => headers[tab]!.indexOf(keyColumn(tab));

  static int versionIndex(String tab) {
    final idx = headers[tab]!.indexOf('version');
    return idx;
  }
}

/// Turns a JSON-ish payload into a positional row for [tab].
List<Object?> rowFor(
  String tab,
  Map<String, dynamic> payload, {
  DateTime? syncedAt,
}) {
  final header = SheetTabs.headers[tab]!;
  return header.map((column) {
    if (column == 'syncedAt' && tab == SheetTabs.habitLogs) {
      return (syncedAt ?? DateTime.now()).toIso8601String();
    }
    final value = payload[column];
    if (value == null) return '';
    if (value is bool) return value ? 'TRUE' : 'FALSE';
    return value.toString();
  }).toList();
}

Map<String, dynamic> payloadFromRow(String tab, List<Object?> row) {
  final header = SheetTabs.headers[tab]!;
  final out = <String, dynamic>{};
  for (var i = 0; i < header.length; i++) {
    out[header[i]] = i < row.length ? row[i] : '';
  }
  return out;
}
