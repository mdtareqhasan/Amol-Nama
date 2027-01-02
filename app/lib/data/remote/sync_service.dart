import 'dart:convert';

import 'package:drift/drift.dart';

import '../local/app_database.dart';
import '../repository/amol_repository.dart';
import 'sheet_schema.dart';
import 'workbook_api.dart';

enum SyncState { idle, syncing, offline, needsReconnect, error }

class SyncOutcome {
  const SyncOutcome({
    required this.pushed,
    required this.pulled,
    required this.conflicts,
    this.error,
  });

  final int pushed;
  final int pulled;
  final int conflicts;
  final String? error;

  bool get ok => error == null;
}

/// Replays the offline queue against the workbook and folds remote rows back
/// into the local cache. Append-only entities are written with a client
/// generated id so a retry can never duplicate a row.
class SyncService {
  SyncService({required this.repository, required this.api});

  final AmolRepository repository;
  final WorkbookApi api;

  static const Set<String> appendOnly = <String>{'habitLog', 'audit'};

  SyncState state = SyncState.idle;
  String? lastError;
  DateTime? lastSyncedAt;
  int lastConflicts = 0;

  /// Creates the Drive folder + spreadsheet and seeds the local workbook id.
  Future<WorkbookRef> provision({
    required String title,
    required String mode,
    required String ownerEmail,
  }) async {
    final ref = await api.createWorkbook(
      title: title,
      folderName: 'আমলনামা',
      mode: mode,
      ownerEmail: ownerEmail,
    );
    await repository.setSetting(
      AmolRepository.spreadsheetIdKey,
      ref.spreadsheetId,
    );
    await repository.setSetting(AmolRepository.folderIdKey, ref.folderId);
    await repository.setSetting(AmolRepository.modeKey, mode);
    // First sync to a brand-new sheet must carry everything already stored
    // locally (personal -> group migration, or first-ever backup).
    final includeNotes =
        (await repository.getSetting(AmolRepository.privateNotesKey)) != 'true';
    await repository.enqueueAllLocalData(includeNotes: includeNotes);
    return ref;
  }

  /// [push] can be disabled for the group-join validation pull, where the
  /// member does not have write access to the sheet yet.
  Future<SyncOutcome> sync({
    required String spreadsheetId,
    bool pull = true,
    bool push = true,
  }) async {
    state = SyncState.syncing;
    lastError = null;
    var pushed = 0;
    var pulled = 0;
    var conflicts = 0;
    try {
      final allPending = push
          ? await repository.pendingOperations()
          : const <SyncQueueRow>[];
      // Dedupe by entity (e.g. provision's full-snapshot enqueue on top of
      // already-queued ops): keep only the newest op per entity, otherwise a
      // single sync would append duplicate rows for the same habit. Dropped
      // duplicates are cleared after a successful push.
      final byEntity = <String, SyncQueueRow>{};
      final droppedIds = <int>[];
      for (final op in allPending) {
        final key = '${op.entityType}|${op.entityId}';
        final previous = byEntity[key];
        if (previous != null) droppedIds.add(previous.id);
        byEntity[key] = op;
      }
      final pending = byEntity.values.toList()
        ..sort((a, b) => a.id.compareTo(b.id));
      if (pending.isNotEmpty) {
        final result = await _push(spreadsheetId, pending);
        pushed = result.pushed;
        conflicts += result.conflicts;
        if (droppedIds.isNotEmpty) {
          await repository.markSynced(droppedIds);
        }
      }
      if (pull) {
        pulled = await _pull(spreadsheetId);
      }
      lastSyncedAt = DateTime.now();
      lastConflicts = conflicts;
      state = SyncState.idle;
      return SyncOutcome(pushed: pushed, pulled: pulled, conflicts: conflicts);
    } on GoogleApiException catch (e) {
      lastError = e.message;
      state = e.isUnauthorized ? SyncState.needsReconnect : SyncState.error;
      return SyncOutcome(
        pushed: pushed,
        pulled: pulled,
        conflicts: conflicts,
        error: e.message,
      );
    } catch (e) {
      lastError = e.toString();
      state = SyncState.error;
      return SyncOutcome(
        pushed: pushed,
        pulled: pulled,
        conflicts: conflicts,
        error: e.toString(),
      );
    }
  }

  Future<({int pushed, int conflicts})> _push(
    String spreadsheetId,
    List<SyncQueueRow> pending,
  ) async {
    var pushed = 0;
    var conflicts = 0;
    final byTab = <String, List<SyncQueueRow>>{};
    for (final op in pending) {
      byTab
          .putIfAbsent(
            SheetTabs.tabForEntity(op.entityType),
            () => <SyncQueueRow>[],
          )
          .add(op);
    }

    for (final entry in byTab.entries) {
      final tab = entry.key;
      final remote = await api.readTab(spreadsheetId, tab);
      final keyIndex = SheetTabs.keyIndex(tab);
      final versionIndex = SheetTabs.versionIndex(tab);
      final index = <String, int>{};
      for (var i = 1; i < remote.length; i++) {
        final row = remote[i];
        if (row.length > keyIndex) {
          final key = row[keyIndex]?.toString();
          if (key != null && key.isNotEmpty) index[key] = i;
        }
      }

      final appends = <List<Object?>>[];
      final appendIds = <int>[];
      for (final op in entry.value) {
        final payload = jsonDecode(op.payload) as Map<String, dynamic>;
        final key = op.entityId;
        final isAppendOnly = appendOnly.contains(op.entityType);
        final existingRow = index[key];

        if (isAppendOnly) {
          if (existingRow != null) {
            // Already present from an earlier attempt: idempotent no-op.
            await repository.markSynced(<int>[op.id]);
            continue;
          }
          appends.add(rowFor(tab, payload, syncedAt: DateTime.now()));
          appendIds.add(op.id);
          continue;
        }

        if (existingRow != null) {
          final remoteRow = remote[existingRow];
          final remoteVersion =
              versionIndex >= 0 && remoteRow.length > versionIndex
              ? int.tryParse(remoteRow[versionIndex].toString()) ?? 0
              : 0;
          final localVersion = int.tryParse('${payload['version'] ?? 0}') ?? 0;
          if (remoteVersion > localVersion) {
            // Remote is newer: keep remote, flag the conflict for the UI.
            conflicts++;
            await repository.markSynced(<int>[
              op.id,
            ], error: 'দূরের সংস্করণ নতুন — স্থানীয় পরিবর্তন বাতিল');
            continue;
          }
          await api.updateRows(
            spreadsheetId,
            tab,
            existingRow + 1,
            <List<Object?>>[rowFor(tab, payload)],
          );
          await repository.markSynced(<int>[op.id]);
          pushed++;
          continue;
        }

        appends.add(rowFor(tab, payload));
        appendIds.add(op.id);
      }

      if (appends.isNotEmpty) {
        try {
          await api.appendRows(spreadsheetId, tab, appends);
          await repository.markSynced(appendIds);
          pushed += appends.length;
        } on GoogleApiException catch (e) {
          await repository.incrementAttempts(appendIds);
          await repository.markSynced(appendIds, error: e.message);
          rethrow;
        }
      }
    }
    return (pushed: pushed, conflicts: conflicts);
  }

  /// Folds remote rows into the local cache. Newer remote versions win.
  Future<int> _pull(String spreadsheetId) async {
    var applied = 0;

    final habits = await api.readTab(spreadsheetId, SheetTabs.habits);
    for (var i = 1; i < habits.length; i++) {
      final row = payloadFromRow(SheetTabs.habits, habits[i]);
      final id = '${row['habitId']}';
      if (id.isEmpty) continue;
      final existing = await (repository.db.select(
        repository.db.habitRows,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      final remoteVersion = int.tryParse('${row['version']}') ?? 1;
      if (existing != null && existing.version >= remoteVersion) continue;
      await repository.db
          .into(repository.db.habitRows)
          .insertOnConflictUpdate(
            HabitRowsCompanion.insert(
              id: id,
              ownerMemberId: '${row['ownerMemberId']}',
              title: '${row['title']}',
              titleEn: Value(
                '${row['titleEn']}'.isEmpty ? null : '${row['titleEn']}',
              ),
              category: '${row['category']}',
              polarity: Value(
                '${row['polarity']}'.isEmpty
                    ? 'positive'
                    : '${row['polarity']}',
              ),
              target: Value('${row['target']}'),
              targetEn: Value(
                '${row['targetEn']}'.isEmpty ? null : '${row['targetEn']}',
              ),
              frequency: Value(
                '${row['frequency']}'.isEmpty ? 'daily' : '${row['frequency']}',
              ),
              active: Value('${row['active']}'.toUpperCase() != 'FALSE'),
              sortOrder: Value(int.tryParse('${row['sortOrder']}') ?? 0),
              version: Value(remoteVersion),
              createdAt:
                  DateTime.tryParse('${row['createdAt']}') ?? DateTime.now(),
            ),
          );
      applied++;
    }

    final logs = await api.readTab(spreadsheetId, SheetTabs.habitLogs);
    for (var i = 1; i < logs.length; i++) {
      final row = payloadFromRow(SheetTabs.habitLogs, logs[i]);
      final eventId = '${row['eventId']}';
      if (eventId.isEmpty) continue;
      final exists = await (repository.db.select(
        repository.db.habitLogRows,
      )..where((t) => t.eventId.equals(eventId))).getSingleOrNull();
      if (exists != null) continue;
      await repository.db
          .into(repository.db.habitLogRows)
          .insert(
            HabitLogRowsCompanion.insert(
              eventId: eventId,
              habitId: '${row['habitId']}',
              memberId: '${row['memberId']}',
              date: '${row['date']}',
              status: '${row['status']}',
              value: Value(double.tryParse('${row['value']}')),
              note: Value('${row['note']}'.isEmpty ? null : '${row['note']}'),
              clientTime:
                  DateTime.tryParse('${row['clientTime']}') ?? DateTime.now(),
              syncedAt: Value(DateTime.tryParse('${row['syncedAt']}')),
            ),
          );
      applied++;
    }

    final members = await api.readTab(spreadsheetId, SheetTabs.members);
    for (var i = 1; i < members.length; i++) {
      final row = payloadFromRow(SheetTabs.members, members[i]);
      final id = '${row['memberId']}';
      if (id.isEmpty) continue;
      await repository.db
          .into(repository.db.memberRows)
          .insertOnConflictUpdate(
            MemberRowsCompanion.insert(
              memberId: id,
              email: '${row['email']}',
              displayName: '${row['displayName']}',
              role: Value(
                '${row['role']}'.isEmpty ? 'member' : '${row['role']}',
              ),
              status: Value(
                '${row['status']}'.isEmpty ? 'active' : '${row['status']}',
              ),
              joinedAt:
                  DateTime.tryParse('${row['joinedAt']}') ?? DateTime.now(),
              removedAt: Value(DateTime.tryParse('${row['removedAt']}')),
            ),
          );
      applied++;
    }

    final invites = await api.readTab(spreadsheetId, SheetTabs.invites);
    for (var i = 1; i < invites.length; i++) {
      final row = payloadFromRow(SheetTabs.invites, invites[i]);
      final id = '${row['inviteId']}';
      if (id.isEmpty) continue;
      await repository.db
          .into(repository.db.inviteRows)
          .insertOnConflictUpdate(
            InviteRowsCompanion.insert(
              inviteId: id,
              tokenHash: '${row['tokenHash']}',
              createdBy: '${row['createdBy']}',
              expiresAt:
                  DateTime.tryParse('${row['expiresAt']}') ?? DateTime.now(),
              maxUses: Value(int.tryParse('${row['maxUses']}') ?? 25),
              uses: Value(int.tryParse('${row['uses']}') ?? 0),
              status: Value(
                '${row['status']}'.isEmpty ? 'active' : '${row['status']}',
              ),
            ),
          );
      applied++;
    }

    final notes = await api.readTab(spreadsheetId, SheetTabs.dailyNotes);
    for (var i = 1; i < notes.length; i++) {
      final row = payloadFromRow(SheetTabs.dailyNotes, notes[i]);
      final id = '${row['noteId']}';
      if (id.isEmpty) continue;
      final version = int.tryParse('${row['version']}') ?? 1;
      final existing = await (repository.db.select(
        repository.db.dailyNoteRows,
      )..where((t) => t.noteId.equals(id))).getSingleOrNull();
      if (existing != null && existing.version >= version) continue;
      await repository.db
          .into(repository.db.dailyNoteRows)
          .insertOnConflictUpdate(
            DailyNoteRowsCompanion.insert(
              noteId: id,
              memberId: '${row['memberId']}',
              date: '${row['date']}',
              mood: Value('${row['mood']}'.isEmpty ? null : '${row['mood']}'),
              note: '${row['note']}',
              version: Value(version),
              clientTime:
                  DateTime.tryParse('${row['clientTime']}') ?? DateTime.now(),
            ),
          );
      applied++;
    }

    // Audit log is append-only on push; pull folds missing rows back so a
    // second device/admin sees the same trail. (Goals and Sheet Settings are
    // not pulled: goals have no repository/UI yet, and local settings are
    // device-local by design.)
    final audit = await api.readTab(spreadsheetId, SheetTabs.auditLog);
    for (var i = 1; i < audit.length; i++) {
      final row = payloadFromRow(SheetTabs.auditLog, audit[i]);
      final auditId = '${row['auditId']}';
      if (auditId.isEmpty) continue;
      final exists = await (repository.db.select(
        repository.db.auditRows,
      )..where((t) => t.auditId.equals(auditId))).getSingleOrNull();
      if (exists != null) continue;
      await repository.db
          .into(repository.db.auditRows)
          .insert(
            AuditRowsCompanion.insert(
              auditId: auditId,
              actorMemberId: '${row['actorMemberId']}',
              action: '${row['action']}',
              entityId: '${row['entityId']}',
              timestamp:
                  DateTime.tryParse('${row['timestamp']}') ?? DateTime.now(),
              details: Value(
                '${row['details']}'.isEmpty ? null : '${row['details']}',
              ),
            ),
          );
      applied++;
    }

    return applied;
  }

  /// Group membership: the admin's spreadsheet is the source of truth and
  /// Drive permission is the actual access boundary.
  Future<void> grantMemberAccess({
    required String spreadsheetId,
    required String email,
  }) => api.grantAccess(spreadsheetId, email);

  Future<void> revokeMemberAccess({
    required String spreadsheetId,
    required String email,
  }) => api.revokeAccess(spreadsheetId, email);
}
