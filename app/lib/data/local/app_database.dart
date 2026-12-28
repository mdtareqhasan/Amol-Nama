import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Habit definition. `polarity` is `positive` (do it) or `negative`
/// (avoid it — a completed day means the habit was avoided).
class HabitRows extends Table {
  TextColumn get id => text()();
  TextColumn get ownerMemberId => text()();
  TextColumn get title => text()();
  TextColumn get titleEn => text().nullable()();
  TextColumn get category => text()();
  TextColumn get polarity => text().withDefault(const Constant('positive'))();
  TextColumn get target => text().withDefault(const Constant('daily'))();
  TextColumn get targetEn => text().nullable()();
  TextColumn get frequency => text().withDefault(const Constant('daily'))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Append-only completion events. Undoing writes a new compensating event;
/// the effective status of a day is the newest event by [clientTime].
class HabitLogRows extends Table {
  TextColumn get eventId => text()();
  TextColumn get habitId => text()();
  TextColumn get memberId => text()();
  TextColumn get date => text()(); // yyyy-MM-dd in the member's local day
  TextColumn get status => text()(); // done | partial | skipped | missed | undone
  RealColumn get value => real().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get clientTime => dateTime()();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {eventId};
}

class DailyNoteRows extends Table {
  TextColumn get noteId => text()();
  TextColumn get memberId => text()();
  TextColumn get date => text()();
  TextColumn get mood => text().nullable()();
  TextColumn get note => text()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get clientTime => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {noteId};
}

class MemberRows extends Table {
  TextColumn get memberId => text()();
  TextColumn get email => text()();
  TextColumn get displayName => text()();
  TextColumn get role => text().withDefault(const Constant('member'))();
  TextColumn get status => text().withDefault(const Constant('active'))();
  DateTimeColumn get joinedAt => dateTime()();
  DateTimeColumn get removedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {memberId};
}

class InviteRows extends Table {
  TextColumn get inviteId => text()();
  TextColumn get tokenHash => text()();
  TextColumn get createdBy => text()();
  DateTimeColumn get expiresAt => dateTime()();
  IntColumn get maxUses => integer().withDefault(const Constant(25))();
  IntColumn get uses => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('active'))();

  @override
  Set<Column<Object>> get primaryKey => {inviteId};
}

class GoalRows extends Table {
  TextColumn get goalId => text()();
  TextColumn get memberId => text()();
  TextColumn get habitId => text().nullable()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  RealColumn get targetRate => real()();
  TextColumn get status => text().withDefault(const Constant('active'))();

  @override
  Set<Column<Object>> get primaryKey => {goalId};
}

class SettingRows extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

class SyncQueueRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get operation => text()();
  TextColumn get payload => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

class ReportSnapshotRows extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get rangeStart => text()();
  TextColumn get rangeEnd => text()();
  TextColumn get memberId => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SyncCursorRows extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

class AuditRows extends Table {
  TextColumn get auditId => text()();
  TextColumn get actorMemberId => text()();
  TextColumn get action => text()();
  TextColumn get entityId => text()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get details => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {auditId};
}

@DriftDatabase(
  tables: <Type>[
    HabitRows,
    HabitLogRows,
    DailyNoteRows,
    MemberRows,
    InviteRows,
    GoalRows,
    SettingRows,
    SyncQueueRows,
    ReportSnapshotRows,
    SyncCursorRows,
    AuditRows,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // v2 adds the English title/target columns used by the bilingual UI.
      if (from < 2) {
        await m.addColumn(habitRows, habitRows.titleEn);
        await m.addColumn(habitRows, habitRows.targetEn);
      }
    },
  );
}
