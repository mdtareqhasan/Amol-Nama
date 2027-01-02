import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/localization.dart';
import '../../core/strings.dart';
import '../../core/theme/paper_theme.dart';
import '../../data/remote/sync_service.dart';
import '../../data/remote/workbook_api.dart';
import '../../data/repository/amol_repository.dart';
import '../common/localized_text.dart';
import '../common/paper_widgets.dart';
import '../onboarding/onboarding_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;
  String? _message;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final me = ref.watch(currentMemberProvider).value;
    final pending = ref.watch(pendingSyncCountProvider).value ?? 0;
    final syncState = ref.watch(syncStatusProvider);
    final spreadsheetId = ref.watch(spreadsheetIdProvider).value;
    final languageCode = AppLanguage.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          t(context, 'settings.title'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
        children: <Widget>[
          PremiumCard(
            padding: const EdgeInsets.all(18),
            child: me == null
                ? Text(t(context, 'settings.notSignedIn'))
                : Row(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: PaperPalette.softSage,
                        child: Text(
                          me.displayName.characters.first,
                          style: const TextStyle(
                            color: PaperPalette.emerald,
                            fontWeight: FontWeight.w700,
                            fontSize: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              me.displayName,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              me.email,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: PaperPalette.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Chip(
                        label: Text(
                          me.isAdmin
                              ? t(context, 'settings.admin')
                              : t(context, 'settings.member'),
                        ),
                        backgroundColor: PaperPalette.softSage,
                        side: BorderSide.none,
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 4),
          const _LanguageSection(),
          PaperSection(
            title: t(context, 'settings.google'),
            child: PremiumCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    session == null
                        ? t(context, 'settings.googleHint')
                        : '${t(context, 'settings.connected')}: ${session.email}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: PaperPalette.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      if (session == null)
                        FilledButton.icon(
                          onPressed: _busy ? null : _signIn,
                          icon: const Icon(Icons.login),
                          label: Text(t(context, 'settings.connectGoogle')),
                        )
                      else
                        OutlinedButton.icon(
                          onPressed: _busy ? null : _signOut,
                          icon: const Icon(Icons.logout),
                          label: Text(t(context, 'settings.disconnect')),
                        ),
                      if (session != null)
                        FilledButton.tonalIcon(
                          onPressed: _busy ? null : _provision,
                          icon: const Icon(Icons.cloud_upload_outlined),
                          label: Text(t(context, 'settings.createWorkbook')),
                        ),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _sync,
                        icon: const Icon(Icons.sync),
                        label: Text(
                          '${t(context, 'settings.syncNow')} (${numberIn(context, pending)})',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    worksheetStatusLabel(
                      context,
                      spreadsheetId,
                      ref.watch(workbookApiProvider),
                    ),
                    style: const TextStyle(color: PaperPalette.inkSoft),
                  ),
                  Text(
                    '${t(context, 'settings.syncStatus')}: ${_stateLabel(context, syncState)}',
                    style: const TextStyle(color: PaperPalette.inkSoft),
                  ),
                  if (ref.read(syncServiceProvider).lastSyncedAt != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${t(context, 'settings.syncStatus')}: ${bnDate(ref.read(syncServiceProvider).lastSyncedAt!)}',
                        style: const TextStyle(
                          color: PaperPalette.textSecondary,
                        ),
                      ),
                    ),
                  if (spreadsheetId != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: SelectableText(
                        'https://docs.google.com/spreadsheets/d/$spreadsheetId',
                        style: const TextStyle(
                          color: PaperPalette.emerald,
                          fontSize: 12,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  if (_message != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _message!,
                        style: const TextStyle(
                          color: PaperPalette.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const _PrivacyToggles(),
          PaperSection(
            title: t(context, 'references.title'),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(t(context, 'settings.references')),
              subtitle: Text(
                t(context, 'references.subtitle'),
                style: const TextStyle(color: PaperPalette.inkSoft),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/references'),
            ),
          ),
          PaperSection(
            title: t(context, 'settings.catalog'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  t(context, 'settings.catalogHint'),
                  style: const TextStyle(color: PaperPalette.inkSoft),
                ),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: _busy ? null : _importCatalog,
                  icon: const Icon(Icons.playlist_add),
                  label: Text(t(context, 'settings.importCatalog')),
                ),
              ],
            ),
          ),
          PaperSection(
            title: t(context, 'settings.onboarding'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  t(context, 'settings.onboardingHint'),
                  style: const TextStyle(color: PaperPalette.inkSoft),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    await ref
                        .read(repositoryProvider)
                        .setSetting('onboarding.done', 'false');
                    ref.invalidate(onboardingDoneProvider);
                    if (context.mounted) context.go('/onboarding');
                  },
                  icon: const Icon(Icons.waving_hand_outlined),
                  label: Text(t(context, 'settings.replayOnboarding')),
                ),
              ],
            ),
          ),
          PaperSection(
            title: t(context, 'settings.about'),
            child: PremiumCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    t(context, 'settings.aboutHint'),
                    style: const TextStyle(color: PaperPalette.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    languageCode == english
                        ? 'Version 1.0.0+1'
                        : 'সংস্করণ 1.0.0+1',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: PaperPalette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (languageCode.isEmpty) const SizedBox.shrink(),
        ],
      ),
    );
  }

  String _stateLabel(BuildContext context, SyncState state) => switch (state) {
    SyncState.idle => t(context, 'settings.syncIdle'),
    SyncState.syncing => t(context, 'settings.syncRunning'),
    SyncState.offline => t(context, 'settings.syncOffline'),
    SyncState.needsReconnect => t(context, 'settings.syncReconnect'),
    SyncState.error => t(context, 'settings.syncError'),
  };

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await signInWithGoogle(ref);
      await ref.read(defaultAmolProvider.future);
      // Signed in: pull/push anything already queued, without prompting.
      attemptAutoSync(ref);
      setState(() => _message = t(context, 'settings.connected'));
    } catch (e) {
      setState(() => _message = '${t(context, 'settings.syncError')}: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    setState(() => _busy = true);
    try {
      await ref.read(googleAuthProvider).signOut();
      ref.read(sessionProvider.notifier).set(null);
      ref.read(demoModeProvider.notifier).set(true);
      await ref
          .read(repositoryProvider)
          .setSetting(AmolRepository.googleConnectedKey, 'false');
      if (mounted) setState(() => _message = t(context, 'settings.disconnect'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _provision() async {
    final repo = ref.read(repositoryProvider);
    final me = await repo.currentMember();
    if (me == null) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final provisioned = await ref
          .read(syncServiceProvider)
          .provision(
            title: '${L10n.t('app.title', bengali)} — ${me.displayName}',
            mode: 'personal',
            ownerEmail: me.email,
          );
      ref.invalidate(spreadsheetIdProvider);
      // Push everything already on the phone to the new sheet right away.
      // User-initiated: allow the Google consent prompt if scope tokens are
      // not cached (restored sessions have none until first authorization).
      final api = ref.read(workbookApiProvider);
      api.setInteractiveAuth(true);
      SyncOutcome outcome;
      try {
        outcome = await ref
            .read(syncServiceProvider)
            .sync(spreadsheetId: provisioned.spreadsheetId);
      } finally {
        api.setInteractiveAuth(false);
      }
      ref.invalidate(pendingSyncCountProvider);
      if (mounted) {
        setState(
          () => _message =
              '${t(context, 'settings.workbookConnected')}: ${provisioned.url}'
              '${outcome.ok ? '' : '\n${t(context, 'settings.syncError')}: ${outcome.error}'}',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _message = '${t(context, 'settings.syncError')}: $e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sync() async {
    final repo = ref.read(repositoryProvider);
    final sheetId = await repo.getSetting(AmolRepository.spreadsheetIdKey);
    if (sheetId == null) {
      setState(() => _message = t(context, 'settings.workbookNone'));
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    ref.read(syncStatusProvider.notifier).set(SyncState.syncing);
    // Manual sync: allow interactive scope authorization (consent prompt)
    // when no cached token exists, instead of failing with 401.
    final api = ref.read(workbookApiProvider);
    api.setInteractiveAuth(true);
    SyncOutcome outcome;
    try {
      outcome = await ref
          .read(syncServiceProvider)
          .sync(spreadsheetId: sheetId);
    } finally {
      api.setInteractiveAuth(false);
    }
    ref
        .read(syncStatusProvider.notifier)
        .set(ref.read(syncServiceProvider).state);
    ref.invalidate(pendingSyncCountProvider);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = outcome.ok
          ? t(context, 'settings.syncIdle')
          : '${t(context, 'settings.syncError')}: ${outcome.error}';
    });
  }

  Future<void> _importCatalog() async {
    final repo = ref.read(repositoryProvider);
    final me = await repo.currentMember();
    final catalog = await ref.read(habitCatalogProvider.future);
    if (me == null) return;
    setState(() => _busy = true);
    final showSpiritual =
        (await repo.getSetting(AmolRepository.spiritualKey)) != 'false';
    final added = await repo.importCatalog(
      catalog,
      ownerMemberId: me.memberId,
      includeSpiritual: showSpiritual,
    );
    ref.invalidate(dayViewProvider(ref.read(selectedDateProvider)));
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = numberIn(context, added);
    });
  }
}

/// Bengali / English switch. Applies to every screen immediately and is
/// remembered across restarts.
class _LanguageSection extends ConsumerWidget {
  const _LanguageSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languageCode = ref.watch(languageProvider);
    return PaperSection(
      title: t(context, 'settings.language'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            t(context, 'settings.languageHint'),
            style: const TextStyle(color: PaperPalette.inkSoft),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: <ButtonSegment<String>>[
              ButtonSegment(
                value: bengali,
                label: Text(t(context, 'settings.languageBn')),
              ),
              ButtonSegment(
                value: english,
                label: Text(t(context, 'settings.languageEn')),
              ),
            ],
            selected: <String>{languageCode},
            onSelectionChanged: (selection) =>
                ref.read(languageProvider.notifier).set(selection.first),
          ),
        ],
      ),
    );
  }
}

String worksheetStatusLabel(
  BuildContext context,
  String? spreadsheetId,
  Object api,
) {
  if (spreadsheetId == null) return t(context, 'settings.workbookNone');
  return api is GoogleWorkbookApi
      ? t(context, 'settings.workbookConnected')
      : t(context, 'settings.workbookDemo');
}

final spreadsheetIdProvider = FutureProvider<String?>((ref) async {
  return ref
      .watch(repositoryProvider)
      .getSetting(AmolRepository.spreadsheetIdKey);
});

class _PrivacyToggles extends ConsumerStatefulWidget {
  const _PrivacyToggles();

  @override
  ConsumerState<_PrivacyToggles> createState() => _PrivacyTogglesState();
}

class _PrivacyTogglesState extends ConsumerState<_PrivacyToggles> {
  bool? _privateNotes;
  bool? _spiritual;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(repositoryProvider);
    final notes = await repo.getSetting(AmolRepository.privateNotesKey);
    final spiritual = await repo.getSetting(AmolRepository.spiritualKey);
    if (!mounted) return;
    setState(() {
      _privateNotes = notes == 'true';
      _spiritual = spiritual != 'false';
    });
  }

  @override
  Widget build(BuildContext context) {
    return PaperSection(
      title: t(context, 'settings.privacy'),
      child: Column(
        children: <Widget>[
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _privateNotes ?? false,
            title: Text(t(context, 'settings.privateNotes')),
            subtitle: Text(t(context, 'settings.privateNotesHint')),
            onChanged: (value) async {
              setState(() => _privateNotes = value);
              await ref
                  .read(repositoryProvider)
                  .setSetting(AmolRepository.privateNotesKey, value.toString());
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _spiritual ?? true,
            title: Text(t(context, 'settings.showSpiritual')),
            subtitle: Text(t(context, 'settings.showSpiritualHint')),
            onChanged: (value) async {
              setState(() => _spiritual = value);
              await ref
                  .read(repositoryProvider)
                  .setSetting(AmolRepository.spiritualKey, value.toString());
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline),
            title: Text(t(context, 'settings.groupInfo')),
            subtitle: Text(t(context, 'settings.groupInfoHint')),
          ),
        ],
      ),
    );
  }
}
