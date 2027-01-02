import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/localization.dart';
import '../data/local/app_database.dart';
import '../data/remote/google_auth_service.dart';
import '../data/remote/sync_service.dart';
import '../data/remote/workbook_api.dart';
import '../data/repository/amol_repository.dart';
import '../domain/analytics/analytics_engine.dart';
import '../domain/catalog/amol_reference.dart';
import '../domain/catalog/habit_catalog.dart';
import '../domain/models.dart';
import '../domain/suggestions/suggestion_engine.dart';

/// Overridden in `main` (and in tests) with a real or in-memory database.
final databaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('databaseProvider must be overridden');
});

/// App language. Bengali is the default; the value is persisted in settings so
/// the choice survives a restart.
final languageProvider = NotifierProvider<LanguageNotifier, String>(
  LanguageNotifier.new,
);

class LanguageNotifier extends Notifier<String> {
  @override
  String build() => bengali;

  /// Loaded from the database once at startup.
  Future<void> load() async {
    final saved = await ref.read(repositoryProvider).getSetting(languageKey);
    if (saved == english || saved == bengali) state = saved!;
  }

  Future<void> set(String languageCode) async {
    state = languageCode;
    await ref.read(repositoryProvider).setSetting(languageKey, languageCode);
  }

  static const String languageKey = 'app.language';
}

/// Convenience: current language code for any widget.
String languageOf(WidgetRef ref) => ref.watch(languageProvider);

final repositoryProvider = Provider<AmolRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return AmolRepository(db);
});

final habitCatalogProvider = FutureProvider<HabitCatalog>(
  (ref) => HabitCatalog.load(),
);

/// Quran ayat and hadith citations for the catalog amol, loaded once.
final amolReferenceProvider = FutureProvider<AmolReferenceCatalog>(
  (ref) => AmolReferenceCatalog.load(),
);

/// Makes sure the default amol are in place. Runs at startup and again after
/// sign-in, so an empty fresh install never shows an empty checklist. The
/// supplied sheet amol are always added; the extra starter amol are added too
/// unless the user turned them off. Idempotent: catalog rows use a `cat:` id.
final defaultAmolProvider = FutureProvider<int>((ref) async {
  final repo = ref.watch(repositoryProvider);
  final member = await repo.currentMember();
  if (member == null) return 0;
  final catalog = await ref.watch(habitCatalogProvider.future);
  final includeSpiritual =
      (await repo.getSetting(AmolRepository.spiritualKey)) != 'false';
  final added = await repo.importCatalog(
    catalog,
    ownerMemberId: member.memberId,
    includeSpiritual: includeSpiritual,
  );
  if (added > 0) {
    final date = ref.read(selectedDateProvider);
    ref.invalidate(dayViewProvider(date));
  }
  return added;
});

final analyticsEngineProvider = Provider<AnalyticsEngine>(
  (ref) => const AnalyticsEngine(),
);

final suggestionEngineProvider = Provider<SuggestionEngine>(
  (ref) => const SuggestionEngine(),
);

/// `true` until the user connects a Google account. While demo mode is on the
/// app is fully usable against the local cache and the fake workbook API.
final demoModeProvider = NotifierProvider<DemoModeNotifier, bool>(
  DemoModeNotifier.new,
);

class DemoModeNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void set(bool value) => state = value;
}

final googleAuthProvider = Provider<GoogleAuthService>(
  (ref) => GoogleAuthService(),
);

final workbookApiProvider = Provider<WorkbookApi>((ref) {
  if (ref.watch(demoModeProvider)) return FakeWorkbookApi();
  final auth = ref.watch(googleAuthProvider);
  return GoogleWorkbookApi(auth);
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    repository: ref.watch(repositoryProvider),
    api: ref.watch(workbookApiProvider),
  );
});

/// Session for the signed-in account, or null while in demo mode.
final sessionProvider = NotifierProvider<SessionNotifier, GoogleSession?>(
  SessionNotifier.new,
);

class SessionNotifier extends Notifier<GoogleSession?> {
  @override
  GoogleSession? build() => null;

  void set(GoogleSession? session) {
    state = session;
    if (session != null) {
      // Flip out of demo mode FIRST: workbookApiProvider builds a fresh
      // GoogleWorkbookApi only once demo is false, and that new instance is
      // the one that must receive the session. (Previously callers set the
      // session while demo was still true, so the session was attached to a
      // throwaway FakeWorkbookApi and every real Google call then got 401.)
      ref.read(demoModeProvider.notifier).set(false);
      final api = ref.read(workbookApiProvider);
      if (api is GoogleWorkbookApi) api.attachSession(session);
    }
  }
}

/// Full Google sign-in shared by Settings, Group and Onboarding: authenticates,
/// flips out of demo mode + attaches the session (via [SessionNotifier.set]),
/// persists the connected flag for silent restore, and makes sure the local
/// member row matches the Google account.
// ignore: avoid_dynamic_calls
Future<GoogleSession> signInWithGoogle(dynamic ref) async {
  final session = await ref.read(googleAuthProvider).signIn();
  ref.read(sessionProvider.notifier).set(session);
  final repo = ref.read(repositoryProvider);
  await repo.setSetting(AmolRepository.googleConnectedKey, 'true');
  await repo.ensureLocalMember(
    email: session.email,
    displayName: session.displayName,
  );
  ref.invalidate(currentMemberProvider);
  return session;
}

/// Best-effort background sync: does nothing in personal (demo/local) mode or
/// before a workbook exists. Failures are swallowed — the offline queue keeps
/// everything for the next trigger (startup, resume, next log, manual sync).
// ignore: avoid_dynamic_calls
Future<void> attemptAutoSync(dynamic ref) async {
  try {
    if (ref.read(demoModeProvider) || ref.read(sessionProvider) == null) {
      return;
    }
    final repo = ref.read(repositoryProvider);
    final sheetId = await repo.getSetting(AmolRepository.spreadsheetIdKey);
    if (sheetId == null || sheetId.isEmpty) return;
    await ref.read(syncServiceProvider).sync(spreadsheetId: sheetId);
    ref.invalidate(pendingSyncCountProvider);
    ref.invalidate(dayViewProvider(ref.read(selectedDateProvider)));
  } catch (_) {
    // Offline or waiting for group approval: retry on the next trigger.
  }
}

/// Debounces background sync triggers (e.g. after logging). The timer lives
/// in an auto-disposed notifier so it is cancelled with the widget tree —
/// a bare Timer in a widget leaves a pending timer in tests/dispose.
final autoSyncSchedulerProvider =
    NotifierProvider.autoDispose<AutoSyncScheduler, int>(AutoSyncScheduler.new);

class AutoSyncScheduler extends Notifier<int> {
  Timer? _timer;

  @override
  int build() {
    ref.onDispose(() => _timer?.cancel());
    return 0;
  }

  void schedule() {
    state++;
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 2), () {
      attemptAutoSync(ref);
    });
  }
}

final currentMemberProvider = FutureProvider<Member?>((ref) async {
  ref.watch(repositoryProvider);
  return ref.watch(repositoryProvider).currentMember();
});

final habitsProvider = StreamProvider<List<Habit>>((ref) {
  return ref.watch(repositoryProvider).watchHabits();
});

final membersProvider = StreamProvider<List<Member>>((ref) {
  return ref.watch(repositoryProvider).watchMembers();
});

final selectedDateProvider = NotifierProvider<SelectedDateNotifier, DateTime>(
  SelectedDateNotifier.new,
);

class SelectedDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => startOfDay(DateTime.now());

  void set(DateTime date) => state = startOfDay(date);

  void shift(int days) => state = startOfDay(state.add(Duration(days: days)));

  void today() => state = startOfDay(DateTime.now());
}

final reportKindProvider = NotifierProvider<ReportKindNotifier, ReportKind>(
  ReportKindNotifier.new,
);

class ReportKindNotifier extends Notifier<ReportKind> {
  @override
  ReportKind build() => ReportKind.monthly;

  void set(ReportKind kind) => state = kind;
}

/// Member filter for reports; null means "everyone" (group aggregate).
final reportMemberProvider = NotifierProvider<ReportMemberNotifier, String?>(
  ReportMemberNotifier.new,
);

class ReportMemberNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? memberId) => state = memberId;
}

class DayView {
  const DayView({
    required this.date,
    required this.habits,
    required this.states,
    this.note,
  });

  final DateTime date;
  final List<Habit> habits;
  final Map<String, HabitDayState> states;
  final DailyNote? note;

  int get expected => habits.length;
  int get done => states.values.where((s) => s.countsAsSuccess).length;
  int get partial => states.values.where((s) => s.countsAsPartial).length;
  double get rate => expected == 0 ? 0 : (done + partial * 0.5) / expected;

  HabitStatus statusFor(Habit habit) =>
      states[habit.id]?.status ?? HabitStatus.missed;
}

final dayViewProvider = FutureProvider.family<DayView, DateTime>((
  ref,
  date,
) async {
  final repo = ref.watch(repositoryProvider);
  final habits = await repo.habits(activeOnly: true);
  final states = await repo.dayStates(start: date, end: date);
  final member = await repo.currentMember();
  final note = member == null
      ? null
      : await repo.noteFor(member.memberId, date);
  final byHabit = <String, HabitDayState>{};
  for (final state in states[formatDay(date)] ?? const <HabitDayState>[]) {
    byHabit[state.habit.id] = state;
  }
  return DayView(date: date, habits: habits, states: byHabit, note: note);
});

final analyticsProvider =
    FutureProvider.family<
      AnalyticsSummary,
      ({DateTime start, DateTime end, String? memberId})
    >((ref, args) async {
      final repo = ref.watch(repositoryProvider);
      final engine = ref.watch(analyticsEngineProvider);
      final habits = await repo.habits();
      final states = await repo.dayStates(
        start: args.start,
        end: args.end,
        memberId: args.memberId,
      );
      final members = await repo.members();
      final byMember = <String, List<HabitDayState>>{};
      if (args.memberId == null && members.length > 1) {
        for (final member in members.where((m) => m.isActive)) {
          final memberStates = await repo.dayStates(
            start: args.start,
            end: args.end,
            memberId: member.memberId,
          );
          byMember[member.memberId] = memberStates.values
              .expand((e) => e)
              .toList();
        }
      }
      return engine.summarize(
        start: args.start,
        end: args.end,
        habits: habits,
        dayStates: states,
        byMember: byMember,
        members: members,
      );
    });

final pendingSyncCountProvider = FutureProvider<int>((ref) async {
  return ref.watch(repositoryProvider).pendingCount();
});

final syncStatusProvider = NotifierProvider<SyncStatusNotifier, SyncState>(
  SyncStatusNotifier.new,
);

class SyncStatusNotifier extends Notifier<SyncState> {
  @override
  SyncState build() => SyncState.idle;

  void set(SyncState value) => state = value;
}

final suggestionsProvider =
    FutureProvider.family<
      List<Suggestion>,
      ({DateTime start, DateTime end, String? memberId})
    >((ref, args) async {
      final summary = await ref.watch(analyticsProvider(args).future);
      final habits = await ref
          .watch(repositoryProvider)
          .habits(activeOnly: true);
      return ref
          .watch(suggestionEngineProvider)
          .build(
            summary,
            activeHabitCount: habits.length,
            languageCode: ref.watch(languageProvider),
          );
    });
