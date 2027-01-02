import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/catalog/habit_catalog.dart';
import '../../domain/models.dart';
import '../local/app_database.dart';

/// Local source of truth for the UI. Every mutation also enqueues a sync
/// operation so the app works fully offline and the queue is replayed against
/// Google Sheets/Drive when connectivity returns.
class AmolRepository {
  AmolRepository(this.db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase db;
  final Uuid _uuid;

  static const String localMemberKey = 'local.memberId';
  static const String localMemberEmailKey = 'local.memberEmail';
  static const String localMemberNameKey = 'local.memberName';
  static const String groupNameKey = 'group.name';
  static const String groupDescriptionKey = 'group.description';
  static const String groupIdKey = 'group.id';
  static const String privateNotesKey = 'privacy.privateNotes';
  static const String spiritualKey = 'content.showSpiritual';
  static const String spreadsheetIdKey = 'remote.spreadsheetId';
  static const String googleConnectedKey = 'google.connected';
  static const String folderIdKey = 'remote.folderId';
  static const String modeKey = 'app.mode';

  Future<String?> getSetting(String key) async {
    final row = await (db.select(
      db.settingRows,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) async {
    await db
        .into(db.settingRows)
        .insertOnConflictUpdate(
          SettingRowsCompanion.insert(key: key, value: value),
        );
  }

  // ---------------------------------------------------------------- members

  Future<Member> ensureLocalMember({
    required String email,
    required String displayName,
  }) async {
    final existingId = await getSetting(localMemberKey);
    final existing = existingId == null
        ? null
        : await (db.select(
            db.memberRows,
          )..where((t) => t.memberId.equals(existingId))).getSingleOrNull();
    final now = DateTime.now();
    final member = Member(
      memberId: existing?.memberId ?? _uuid.v4(),
      email: email,
      displayName: displayName,
      role: existing?.role ?? 'admin',
      status: 'active',
      joinedAt: existing?.joinedAt ?? now,
    );
    await db
        .into(db.memberRows)
        .insertOnConflictUpdate(
          MemberRowsCompanion.insert(
            memberId: member.memberId,
            email: member.email,
            displayName: member.displayName,
            role: Value(member.role),
            status: Value(member.status),
            joinedAt: member.joinedAt,
          ),
        );
    await setSetting(localMemberKey, member.memberId);
    await setSetting(localMemberEmailKey, email);
    await setSetting(localMemberNameKey, displayName);
    return member;
  }

  Future<Member?> currentMember() async {
    final id = await getSetting(localMemberKey);
    if (id == null) return null;
    final row = await (db.select(
      db.memberRows,
    )..where((t) => t.memberId.equals(id))).getSingleOrNull();
    return row == null ? null : _toMember(row);
  }

  Stream<List<Member>> watchMembers() {
    return (db.select(db.memberRows)
          ..orderBy([(t) => OrderingTerm.asc(t.displayName)]))
        .watch()
        .map((rows) => rows.map(_toMember).toList());
  }

  Future<List<Member>> members() async =>
      (await (db.select(
            db.memberRows,
          )..orderBy([(t) => OrderingTerm.asc(t.displayName)])).get())
          .map(_toMember)
          .toList();

  Future<void> upsertMember(Member member) async {
    await db
        .into(db.memberRows)
        .insertOnConflictUpdate(
          MemberRowsCompanion.insert(
            memberId: member.memberId,
            email: member.email,
            displayName: member.displayName,
            role: Value(member.role),
            status: Value(member.status),
            joinedAt: member.joinedAt,
            removedAt: Value(member.removedAt),
          ),
        );
    await _enqueue('member', member.memberId, 'upsert', member);
  }

  // ----------------------------------------------------------------- habits

  Stream<List<Habit>> watchHabits() {
    return (db.select(db.habitRows)..orderBy([
          (t) => OrderingTerm.asc(t.sortOrder),
          (t) => OrderingTerm.asc(t.title),
        ]))
        .watch()
        .map((rows) => rows.map(_toHabit).toList());
  }

  Future<List<Habit>> habits({bool activeOnly = false}) async {
    final query = db.select(db.habitRows)
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.title),
      ]);
    if (activeOnly) query.where((t) => t.active.equals(true));
    return (await query.get()).map(_toHabit).toList();
  }

  Future<Habit> addHabit({
    required String title,
    required String category,
    required String ownerMemberId,
    String polarity = 'positive',
    String target = 'প্রতিদিন',
    String frequency = 'daily',
    String? catalogId,
    String? titleEn,
    String? targetEn,
  }) async {
    final existing = await habits();
    final habit = Habit(
      // Catalog-derived amol keep a deterministic id so a re-import updates the
      // existing row instead of creating a duplicate.
      id: catalogId == null ? _uuid.v4() : 'cat:$catalogId',
      ownerMemberId: ownerMemberId,
      title: title.trim(),
      titleEn: titleEn,
      category: category,
      polarity: polarity,
      target: target,
      targetEn: targetEn,
      frequency: frequency,
      active: true,
      sortOrder: existing.length,
      version: 1,
      createdAt: DateTime.now(),
    );
    await _writeHabit(habit);
    return habit;
  }

  Future<void> updateHabit(Habit habit) async {
    final next = habit.copyWith(version: habit.version + 1);
    await _writeHabit(next);
  }

  Future<void> setHabitActive(String habitId, bool active) async {
    final all = await habits();
    final habit = all.where((h) => h.id == habitId).firstOrNull;
    if (habit == null) return;
    await _writeHabit(
      habit.copyWith(active: active, version: habit.version + 1),
    );
  }

  Future<void> _writeHabit(Habit habit) async {
    await db
        .into(db.habitRows)
        .insertOnConflictUpdate(
          HabitRowsCompanion.insert(
            id: habit.id,
            ownerMemberId: habit.ownerMemberId,
            title: habit.title,
            titleEn: Value(habit.titleEn),
            category: habit.category,
            polarity: Value(habit.polarity),
            target: Value(habit.target),
            targetEn: Value(habit.targetEn),
            frequency: Value(habit.frequency),
            active: Value(habit.active),
            sortOrder: Value(habit.sortOrder),
            version: Value(habit.version),
            createdAt: habit.createdAt,
          ),
        );
    await _enqueue('habit', habit.id, 'upsert', habit);
  }

  /// Imports the verified starter catalog. `includeSpiritual` and
  /// `includeNegative` let the user opt out of either group.
  ///
  /// Catalog amol are written with a deterministic `cat:<id>` key, so importing
  /// again updates the row (including the English title) instead of creating a
  /// duplicate. Rows the user already created by hand with the same Bengali
  /// title are left untouched.
  Future<int> importCatalog(
    HabitCatalog catalog, {
    required String ownerMemberId,
    bool includeSpiritual = true,
    bool includeNegative = true,
    bool sheetOnly = false,
    bool includeExtras = true,
  }) async {
    final existing = await habits();
    final existingById = {for (final h in existing) h.id: h};
    final existingTitles = existing.map((h) => h.title).toSet();
    final items = sheetOnly ? catalog.sheetHabits : catalog.habits;
    final catalogIndex = <String, int>{
      for (var i = 0; i < catalog.habits.length; i++) catalog.habits[i].id: i,
    };
    var added = 0;
    for (final item in items) {
      // `spiritual` is the legacy category id; the sheet's salah and dua groups
      // are the same opt-out for the newer catalog.
      final spiritual =
          item.categoryId == 'spiritual' ||
          HabitCatalog.spiritualCategories.contains(item.categoryId);
      if (spiritual && !includeSpiritual) continue;
      if (item.isNegative && !includeNegative) continue;
      if (!includeExtras &&
          !HabitCatalog.sheetCategories.contains(item.categoryId)) {
        continue;
      }
      final id = 'cat:${item.id}';
      final categoryTitle = catalog.categoryTitle(item.categoryId);
      final sortOrder = catalogIndex[item.id] ?? existing.length;
      final current = existingById[id];
      if (current != null) {
        // Catalog sync: apply title/target/order changes from newer catalog
        // versions to already-seeded rows (one-time per change, versioned so
        // Sheets sync resolves by version). Unchanged rows write nothing, so
        // re-import stays idempotent.
        final changed =
            current.title != item.title ||
            current.titleEn != item.titleEn ||
            current.category != categoryTitle ||
            current.polarity != item.polarity ||
            current.target != item.target ||
            current.targetEn != item.targetEn ||
            current.frequency != item.frequency ||
            !current.active ||
            current.sortOrder != sortOrder;
        if (changed) {
          final updated = current.copyWith(
            title: item.title,
            category: categoryTitle,
            polarity: item.polarity,
            target: item.target,
            frequency: item.frequency,
            active: true,
            sortOrder: sortOrder,
            version: current.version + 1,
            titleEn: item.titleEn.isNotEmpty ? item.titleEn : current.titleEn,
            targetEn: item.targetEn.isNotEmpty
                ? item.targetEn
                : current.targetEn,
          );
          await _writeHabit(updated);
          existingById[id] = updated;
        }
        continue;
      }
      if (existingTitles.contains(item.title)) continue;
      final habit = Habit(
        id: id,
        ownerMemberId: ownerMemberId,
        title: item.title,
        titleEn: item.titleEn,
        category: categoryTitle,
        polarity: item.polarity,
        target: item.target,
        targetEn: item.targetEn,
        frequency: item.frequency,
        active: true,
        sortOrder: sortOrder,
        version: 1,
        createdAt: DateTime.now(),
      );
      await _writeHabit(habit);
      added++;
    }
    if (!sheetOnly) {
      // Catalog rows removed in a newer catalog version (e.g. reorganised
      // tasks) are archived, not deleted, so history/events stay intact.
      final catalogIds = <String>{
        for (final h in catalog.habits) 'cat:${h.id}',
      };
      for (final habit in existing) {
        if (habit.id.startsWith('cat:') &&
            !catalogIds.contains(habit.id) &&
            habit.active) {
          await _writeHabit(
            habit.copyWith(active: false, version: habit.version + 1),
          );
        }
      }
    }
    return added;
  }

  // ------------------------------------------------------------------- logs

  /// Append-only: a new event row is written, never an update of an old one.
  Future<void> logHabit({
    required String habitId,
    required String memberId,
    required DateTime date,
    required HabitStatus status,
    String? note,
    double? value,
  }) async {
    final event = HabitLogRowsCompanion.insert(
      eventId: _uuid.v4(),
      habitId: habitId,
      memberId: memberId,
      date: formatDay(date),
      status: status.name,
      value: Value(value),
      note: Value(note),
      clientTime: DateTime.now(),
    );
    await db.into(db.habitLogRows).insert(event);
    await _enqueue('habitLog', event.eventId.value, 'append', {
      'eventId': event.eventId.value,
      'habitId': habitId,
      'memberId': memberId,
      'date': formatDay(date),
      'status': status.name,
      'value': value,
      'note': note,
      'clientTime': DateTime.now().toIso8601String(),
    });
  }

  Future<void> undoHabitLog({
    required String habitId,
    required String memberId,
    required DateTime date,
  }) => logHabit(
    habitId: habitId,
    memberId: memberId,
    date: date,
    status: HabitStatus.undone,
  );

  /// Effective per-day state: newest event per habit wins, and an `undone`
  /// event removes the habit from the day's list.
  Future<Map<String, List<HabitDayState>>> dayStates({
    required DateTime start,
    required DateTime end,
    String? memberId,
  }) async {
    final all = await habits();
    final byId = {for (final h in all) h.id: h};
    final query = db.select(db.habitLogRows)
      ..where((t) => t.date.isBetweenValues(formatDay(start), formatDay(end)))
      ..orderBy([(t) => OrderingTerm.asc(t.clientTime)]);
    if (memberId != null) query.where((t) => t.memberId.equals(memberId));
    final rows = await query.get();

    final newest = <String, HabitLogRow>{};
    for (final row in rows) {
      newest['${row.memberId}|${row.date}|${row.habitId}'] = row;
    }

    final out = <String, List<HabitDayState>>{};
    for (final row in newest.values) {
      final habit = byId[row.habitId];
      if (habit == null) continue;
      final status = parseStatus(row.status);
      if (status == HabitStatus.undone) continue;
      out
          .putIfAbsent(row.date, () => <HabitDayState>[])
          .add(
            HabitDayState(
              habit: habit,
              status: status,
              note: row.note,
              value: row.value,
            ),
          );
    }
    return out;
  }

  /// Every raw event, used by the history screen and by sync reconciliation.
  Future<List<HabitLogRow>> logEvents({
    String? memberId,
    int limit = 500,
  }) async {
    final query = db.select(db.habitLogRows)
      ..orderBy([(t) => OrderingTerm.desc(t.clientTime)])
      ..limit(limit);
    if (memberId != null) query.where((t) => t.memberId.equals(memberId));
    return query.get();
  }

  // ------------------------------------------------------------------ notes

  Future<DailyNote?> noteFor(String memberId, DateTime date) async {
    final day = formatDay(date);
    final row =
        await (db.select(db.dailyNoteRows)
              ..where((t) => t.memberId.equals(memberId) & t.date.equals(day))
              ..orderBy([(t) => OrderingTerm.desc(t.version)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    return DailyNote(
      noteId: row.noteId,
      memberId: row.memberId,
      date: row.date,
      mood: row.mood,
      note: row.note,
      version: row.version,
    );
  }

  Future<void> saveNote({
    required String memberId,
    required DateTime date,
    required String note,
    String? mood,
    bool private = false,
  }) async {
    final previous = await noteFor(memberId, date);
    final entry = DailyNoteRowsCompanion.insert(
      noteId: previous?.noteId ?? _uuid.v4(),
      memberId: memberId,
      date: formatDay(date),
      mood: Value(mood),
      note: note,
      version: Value((previous?.version ?? 0) + 1),
      clientTime: DateTime.now(),
    );
    await db.into(db.dailyNoteRows).insertOnConflictUpdate(entry);
    // Private notes are never queued for the group spreadsheet.
    if (!private) {
      await _enqueue('dailyNote', entry.noteId.value, 'upsert', {
        'noteId': entry.noteId.value,
        'memberId': memberId,
        'date': entry.date.value,
        'mood': mood,
        'note': note,
        'version': entry.version.value,
      });
    }
  }

  // ---------------------------------------------------------------- invites

  /// is never persisted in plaintext; only its hash is stored.
  Future<({Invite invite, String token})> issueInvite({
    required String createdBy,
    Duration ttl = const Duration(days: 14),
    int maxUses = 25,
  }) async {
    final token = '${_uuid.v4()}${_uuid.v4()}'.replaceAll('-', '');
    final invite = Invite(
      inviteId: _uuid.v4(),
      tokenHash: hashInviteToken(token),
      createdBy: createdBy,
      expiresAt: DateTime.now().add(ttl),
      maxUses: maxUses,
      uses: 0,
      status: 'active',
    );
    await db
        .into(db.inviteRows)
        .insertOnConflictUpdate(
          InviteRowsCompanion.insert(
            inviteId: invite.inviteId,
            tokenHash: invite.tokenHash,
            createdBy: invite.createdBy,
            expiresAt: invite.expiresAt,
            maxUses: Value(invite.maxUses),
            uses: Value(invite.uses),
            status: Value(invite.status),
          ),
        );
    await _enqueue('invite', invite.inviteId, 'upsert', invite);
    return (invite: invite, token: token);
  }

  Future<List<Invite>> invites() async =>
      (await (db.select(
            db.inviteRows,
          )..orderBy([(t) => OrderingTerm.desc(t.expiresAt)])).get())
          .map(
            (r) => Invite(
              inviteId: r.inviteId,
              tokenHash: r.tokenHash,
              createdBy: r.createdBy,
              expiresAt: r.expiresAt,
              maxUses: r.maxUses,
              uses: r.uses,
              status: r.status,
            ),
          )
          .toList();

  Future<void> revokeInvite(String inviteId) async {
    final row = await (db.select(
      db.inviteRows,
    )..where((t) => t.inviteId.equals(inviteId))).getSingleOrNull();
    if (row == null) return;
    await db
        .into(db.inviteRows)
        .insertOnConflictUpdate(
          InviteRowsCompanion.insert(
            inviteId: row.inviteId,
            tokenHash: row.tokenHash,
            createdBy: row.createdBy,
            expiresAt: row.expiresAt,
            maxUses: Value(row.maxUses),
            uses: Value(row.uses),
            status: const Value('revoked'),
          ),
        );
    await _enqueue('invite', inviteId, 'revoke', {
      'inviteId': inviteId,
      'status': 'revoked',
    });
  }

  /// Validates a plaintext invite token and records a pending join request.
  /// [memberId] should be the caller's own local member id so the pending
  /// row, the admin's approval and habit ownership all share one identity
  /// (previously a fresh random id was minted, so approvals never matched
  /// the member's own profile and duplicate rows appeared after sync).
  Future<Member> requestJoin({
    required String token,
    required String email,
    required String displayName,
    String? memberId,
  }) async {
    final hash = hashInviteToken(token);
    final row = await (db.select(
      db.inviteRows,
    )..where((t) => t.tokenHash.equals(hash))).getSingleOrNull();
    if (row == null) throw StateError('আমন্ত্রণ লিংকটি সঠিক নয়।');
    final invite = Invite(
      inviteId: row.inviteId,
      tokenHash: row.tokenHash,
      createdBy: row.createdBy,
      expiresAt: row.expiresAt,
      maxUses: row.maxUses,
      uses: row.uses,
      status: row.status,
    );
    if (!invite.isUsable) {
      throw StateError('আমন্ত্রণ লিংকটির মেয়াদ শেষ বা বাতিল।');
    }

    final normalizedEmail = email.trim().toLowerCase();
    Member? existing;
    if (memberId != null) {
      final byId = await (db.select(
        db.memberRows,
      )..where((t) => t.memberId.equals(memberId))).getSingleOrNull();
      existing = byId == null ? null : _toMember(byId);
    }
    existing ??=
        await (db.select(db.memberRows)
              ..where((t) => t.email.equals(normalizedEmail)))
            .getSingleOrNull()
            .then((row) => row == null ? null : _toMember(row));
    // NOTE: the local member row defaults to 'active' (it is the device
    // owner profile), so existence/active locally does NOT mean approved in
    // the group sheet. The caller guards re-joins using the sheet context;
    // here a join always records a pending request for the shared id.
    final member = Member(
      memberId: existing?.memberId ?? memberId ?? _uuid.v4(),
      email: normalizedEmail,
      displayName: displayName.trim().isEmpty ? email : displayName.trim(),
      role: 'member',
      status: 'pending',
      joinedAt: existing?.joinedAt ?? DateTime.now(),
    );
    await upsertMember(member);
    await db
        .into(db.inviteRows)
        .insertOnConflictUpdate(
          InviteRowsCompanion.insert(
            inviteId: row.inviteId,
            tokenHash: row.tokenHash,
            createdBy: row.createdBy,
            expiresAt: row.expiresAt,
            maxUses: Value(row.maxUses),
            uses: Value(row.uses + 1),
            status: Value(row.status),
          ),
        );
    await _enqueue('invite', row.inviteId, 'upsert', {
      'inviteId': row.inviteId,
      'tokenHash': row.tokenHash,
      'expiresAt': row.expiresAt.toIso8601String(),
      'maxUses': row.maxUses,
      'uses': row.uses + 1,
      'status': row.status,
    });
    await _audit('member.request', member.memberId, 'join request via invite');
    return member;
  }

  Future<Member> approveMember(Member member) async {
    final next = member.copyWith(status: 'active');
    await upsertMember(next);
    await _audit('member.approve', member.memberId, member.email);
    return next;
  }

  Future<Member> rejectMember(Member member) async {
    final next = member.copyWith(status: 'rejected');
    await upsertMember(next);
    await _audit('member.reject', member.memberId, member.email);
    return next;
  }

  Future<Member> removeMember(Member member) async {
    final next = member.copyWith(status: 'removed', removedAt: DateTime.now());
    await upsertMember(next);
    // Drop anything still queued for a member who no longer has access.
    await (db.delete(
      db.syncQueueRows,
    )..where((t) => t.payload.like('%"memberId":"${member.memberId}"%'))).go();
    await _audit('member.remove', member.memberId, member.email);
    return next;
  }

  Future<Member> changeRole(Member member, String role) async {
    final next = member.copyWith(role: role);
    await upsertMember(next);
    await _audit('member.role', member.memberId, role);
    return next;
  }

  Future<void> _audit(String action, String entityId, String? details) async {
    final me = await currentMember();
    final row = AuditRowsCompanion.insert(
      auditId: _uuid.v4(),
      actorMemberId: me?.memberId ?? 'system',
      action: action,
      entityId: entityId,
      timestamp: DateTime.now(),
      details: Value(details),
    );
    await db.into(db.auditRows).insert(row);
    await _enqueue('audit', row.auditId.value, 'append', {
      'auditId': row.auditId.value,
      'actorMemberId': row.actorMemberId.value,
      'action': action,
      'entityId': entityId,
      'timestamp': DateTime.now().toIso8601String(),
      'details': details,
    });
  }

  Future<List<AuditRow>> auditTrail({int limit = 100}) async =>
      (db.select(db.auditRows)
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
            ..limit(limit))
          .get();

  /// Queues the full local snapshot for upload to a workbook: used when a
  /// workbook is first provisioned and when a personal user joins a group, so
  /// everything already on the phone reaches the sheet. Push is idempotent
  /// (habits by id/version, logs by event id), so re-queueing rows that are
  /// already on the sheet is harmless. Private notes are skipped by the
  /// caller via [includeNotes] (the local schema has no per-note flag).
  Future<void> enqueueAllLocalData({bool includeNotes = true}) async {
    for (final habit in await habits()) {
      await _writeHabit(habit);
    }
    for (final member in await members()) {
      await upsertMember(member);
    }
    final logs = await db.select(db.habitLogRows).get();
    for (final e in logs) {
      await _enqueue('habitLog', e.eventId, 'append', {
        'eventId': e.eventId,
        'habitId': e.habitId,
        'memberId': e.memberId,
        'date': e.date,
        'status': e.status,
        'value': e.value,
        'note': e.note,
        'clientTime': e.clientTime.toIso8601String(),
      });
    }
    if (includeNotes) {
      final notes = await db.select(db.dailyNoteRows).get();
      for (final n in notes) {
        await _enqueue('dailyNote', n.noteId, 'upsert', {
          'noteId': n.noteId,
          'memberId': n.memberId,
          'date': n.date,
          'mood': n.mood,
          'note': n.note,
          'version': n.version,
        });
      }
    }
    for (final invite in await invites()) {
      await _enqueue('invite', invite.inviteId, 'upsert', invite);
    }
    final audit = await db.select(db.auditRows).get();
    for (final a in audit) {
      await _enqueue('audit', a.auditId, 'append', {
        'auditId': a.auditId,
        'actorMemberId': a.actorMemberId,
        'action': a.action,
        'entityId': a.entityId,
        'timestamp': a.timestamp.toIso8601String(),
        'details': a.details,
      });
    }
  }

  // ------------------------------------------------------------ sync queue

  Future<void> _enqueue(
    String entityType,
    String entityId,
    String operation,
    Object payload,
  ) async {
    await db
        .into(db.syncQueueRows)
        .insert(
          SyncQueueRowsCompanion.insert(
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            payload: jsonEncode(
              payload is Map ? _serialize(payload) : _serializeObject(payload),
            ),
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<List<SyncQueueRow>> pendingOperations({int limit = 200}) async =>
      (db.select(db.syncQueueRows)
            ..orderBy([(t) => OrderingTerm.asc(t.id)])
            ..limit(limit))
          .get();

  Future<int> pendingCount() async {
    final count = db.syncQueueRows.id.count();
    final row = await (db.selectOnly(
      db.syncQueueRows,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  Future<void> markSynced(List<int> ids, {String? error}) async {
    if (ids.isEmpty) return;
    if (error == null) {
      await (db.delete(db.syncQueueRows)..where((t) => t.id.isIn(ids))).go();
    } else {
      await (db.update(db.syncQueueRows)..where((t) => t.id.isIn(ids))).write(
        SyncQueueRowsCompanion(lastError: Value(error)),
      );
    }
  }

  Future<void> incrementAttempts(List<int> ids) async {
    if (ids.isEmpty) return;
    await db.customUpdate(
      'UPDATE sync_queue_rows SET attempts = attempts + 1 WHERE id IN (${ids.join(',')})',
    );
  }

  /// Exponential backoff with a 5 minute ceiling; the sync service waits this
  /// long before retrying a batch that hit a quota or network error.
  Duration backoffFor(int attempts) {
    final seconds = math.min(300, math.pow(2, attempts).toInt());
    return Duration(seconds: seconds);
  }

  // ----------------------------------------------------------- conversions

  Habit _toHabit(HabitRow row) => Habit(
    id: row.id,
    ownerMemberId: row.ownerMemberId,
    title: row.title,
    titleEn: row.titleEn,
    category: row.category,
    polarity: row.polarity,
    target: row.target,
    targetEn: row.targetEn,
    frequency: row.frequency,
    active: row.active,
    sortOrder: row.sortOrder,
    version: row.version,
    createdAt: row.createdAt,
  );

  Member _toMember(MemberRow row) => Member(
    memberId: row.memberId,
    email: row.email,
    displayName: row.displayName,
    role: row.role,
    status: row.status,
    joinedAt: row.joinedAt,
    removedAt: row.removedAt,
  );

  Map<String, dynamic> _serialize(Map<dynamic, dynamic> raw) =>
      raw.map((key, value) => MapEntry(key.toString(), _serializeValue(value)));

  Map<String, dynamic> _serializeObject(Object value) {
    if (value is Habit) {
      return {
        // Sheet header is 'habitId' (rowFor maps payload by header name);
        // the queue entity id used for matching is separate (op.entityId).
        'habitId': value.id,
        'id': value.id,
        'ownerMemberId': value.ownerMemberId,
        'title': value.title,
        'category': value.category,
        'polarity': value.polarity,
        'target': value.target,
        'frequency': value.frequency,
        'active': value.active,
        'sortOrder': value.sortOrder,
        'version': value.version,
        'createdAt': value.createdAt.toIso8601String(),
        'titleEn': value.titleEn ?? '',
        'targetEn': value.targetEn ?? '',
      };
    }
    if (value is Member) {
      return {
        'memberId': value.memberId,
        'email': value.email,
        'displayName': value.displayName,
        'role': value.role,
        'status': value.status,
        'joinedAt': value.joinedAt.toIso8601String(),
        'removedAt': value.removedAt?.toIso8601String(),
      };
    }
    if (value is Invite) {
      return {
        'inviteId': value.inviteId,
        'tokenHash': value.tokenHash,
        'createdBy': value.createdBy,
        'expiresAt': value.expiresAt.toIso8601String(),
        'maxUses': value.maxUses,
        'uses': value.uses,
        'status': value.status,
      };
    }
    return {'value': value.toString()};
  }

  Object? _serializeValue(Object? value) {
    if (value is DateTime) return value.toIso8601String();
    return value;
  }
}

String hashInviteToken(String token) =>
    sha256.convert(utf8.encode(token)).toString();

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
