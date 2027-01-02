import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/localization.dart';
import '../../core/theme/paper_theme.dart';
import '../../data/remote/sync_service.dart';
import '../../data/repository/amol_repository.dart';
import '../../domain/analytics/analytics_engine.dart';
import '../../domain/models.dart';
import '../common/localized_text.dart';
import '../common/paper_widgets.dart';
import '../history/history_screen.dart';
import '../home/home_screen.dart';
import '../settings/settings_screen.dart';

/// Group overview: aggregate progress for everyone, the member's own profile,
/// admin controls for invites, approvals, roles and removal.
class GroupScreen extends ConsumerWidget {
  const GroupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(membersProvider);
    final me = ref.watch(currentMemberProvider).value;
    final kind = ref.watch(reportKindProvider);
    final range = rangeFor(kind, ref.watch(selectedDateProvider));
    final summaryAsync = ref.watch(
      analyticsProvider((start: range.start, end: range.end, memberId: null)),
    );
    final groupName = ref.watch(groupNameProvider).value ?? 'আমার দল';
    final session = ref.watch(sessionProvider);
    final spreadsheetId = ref.watch(spreadsheetIdProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              groupName,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              t(context, 'group.subtitle'),
              style: TextStyle(fontSize: 12, color: PaperPalette.textSecondary),
            ),
          ],
        ),
        actions: <Widget>[
          if (me?.isAdmin ?? false)
            IconButton(
              tooltip: t(context, 'group.renameTooltip'),
              onPressed: () => _renameGroup(context, ref, groupName),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: AsyncView<List<Member>>(
        value: membersAsync,
        data: (members) {
          final active = members.where((m) => m.isActive).toList();
          final pending = members.where((m) => m.isPending).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: <Widget>[
              AsyncView<AnalyticsSummary>(
                value: summaryAsync,
                data: (summary) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        SizedBox(
                          width: 170,
                          child: StatTile(
                            label: t(context, 'group.completionRate'),
                            value: percentIn(context, summary.completionRate),
                            accent: true,
                          ),
                        ),
                        SizedBox(
                          width: 170,
                          child: StatTile(
                            label: t(context, 'group.activeMembers'),
                            value: numberIn(context, active.length),
                          ),
                        ),
                        SizedBox(
                          width: 170,
                          child: StatTile(
                            label: t(context, 'group.pendingMembers'),
                            value: numberIn(context, pending.length),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    PaperSection(
                      title: t(context, 'group.memberProgress'),
                      child: Column(
                        children: summary.memberStats
                            .map(
                              (stat) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  child: Text(
                                    stat.member.displayName.characters.first,
                                  ),
                                ),
                                title: Text(stat.member.displayName),
                                subtitle: Text(
                                  '${numberIn(context, stat.successes)}/${numberIn(context, stat.expected)} ${t(context, 'home.completedOf')}',
                                ),
                                trailing: Text(
                                  percentIn(context, stat.rate),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                onTap: () => ref
                                    .read(reportMemberProvider.notifier)
                                    .set(stat.member.memberId),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
              // Google gate: personal use needs no login, but groups do
              // (the group Sheet lives in the admin's Drive). Once signed
              // in without a workbook yet, offer one-tap group creation.
              if (session == null)
                PaperSection(
                  title: t(context, 'settings.google'),
                  child: _GoogleGatePanel(),
                )
              else if (spreadsheetId == null)
                PaperSection(
                  title: t(context, 'group.createGroup'),
                  child: _CreateGroupPanel(),
                ),
              if ((me?.isAdmin ?? false) && spreadsheetId != null) ...<Widget>[
                PaperSection(
                  title: t(context, 'group.invite'),
                  child: const _InvitePanel(),
                ),
                if (pending.isNotEmpty)
                  PaperSection(
                    title: t(context, 'group.pendingTitle'),
                    child: Column(
                      children: pending
                          .map((m) => _PendingTile(member: m))
                          .toList(),
                    ),
                  ),
              ],
              PaperSection(
                title: t(context, 'group.myProfile'),
                child: me == null
                    ? Text(t(context, 'settings.notSignedIn'))
                    : ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.person_outline),
                        title: Text(me.displayName),
                        subtitle: Text(
                          '${me.email} • ${me.role == 'admin' ? t(context, 'settings.admin') : t(context, 'settings.member')}',
                        ),
                        trailing: TextButton(
                          onPressed: () => ref
                              .read(reportMemberProvider.notifier)
                              .set(me.memberId),
                          child: Text(t(context, 'group.ownInfo')),
                        ),
                      ),
              ),
              if (me?.isAdmin ?? false)
                PaperSection(
                  title: t(context, 'group.management'),
                  child: Column(
                    children: active
                        .map(
                          (m) => _MemberTile(
                            member: m,
                            isSelf: m.memberId == me?.memberId,
                          ),
                        )
                        .toList(),
                  ),
                ),
              const SizedBox(height: 8),
              if (session != null) const _JoinRequestPanel(),
            ],
          );
        },
      ),
    );
  }

  Future<void> _renameGroup(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final controller = TextEditingController(text: current);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t(context, 'group.rename')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: t(context, 'group.rename')),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(t(context, 'today.cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: Text(t(context, 'common.save')),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    await ref
        .read(repositoryProvider)
        .setSetting(AmolRepository.groupNameKey, name);
    ref.invalidate(groupNameProvider);
  }
}

final groupNameProvider = FutureProvider<String>((ref) async {
  final repo = ref.watch(repositoryProvider);
  return await repo.getSetting(AmolRepository.groupNameKey) ??
      L10n.t('group.defaultName', ref.watch(languageProvider));
});

/// Shown on the Group tab when no Google session exists: personal use stays
/// login-free, but a group Sheet needs a signed-in admin/member identity.
class _GoogleGatePanel extends ConsumerStatefulWidget {
  const _GoogleGatePanel();

  @override
  ConsumerState<_GoogleGatePanel> createState() => _GoogleGatePanelState();
}

class _GoogleGatePanelState extends ConsumerState<_GoogleGatePanel> {
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      color: PaperPalette.cream,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(t(context, 'group.gateText')),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _busy ? null : _connect,
            icon: const Icon(Icons.login),
            label: Text(
              _busy
                  ? t(context, 'group.connecting')
                  : t(context, 'group.connectGmail'),
            ),
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: PaperPalette.danger)),
          ],
        ],
      ),
    );
  }

  Future<void> _connect() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await signInWithGoogle(ref);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

/// Creates the group workbook in the signed-in admin's Drive and pushes
/// everything already stored on this phone to it (personal -> group).
class _CreateGroupPanel extends ConsumerStatefulWidget {
  const _CreateGroupPanel();

  @override
  ConsumerState<_CreateGroupPanel> createState() => _CreateGroupPanelState();
}

class _CreateGroupPanelState extends ConsumerState<_CreateGroupPanel> {
  final TextEditingController _name = TextEditingController(text: 'আমার দল');
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(t(context, 'group.createHint')),
          const SizedBox(height: 10),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: t(context, 'group.rename')),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _busy ? null : _create,
            icon: const Icon(Icons.cloud_upload_outlined),
            label: Text(
              _busy
                  ? t(context, 'group.creating')
                  : t(context, 'group.createGroup'),
            ),
          ),
          if (_message != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              _message!,
              style: const TextStyle(color: PaperPalette.textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _create() async {
    final repo = ref.read(repositoryProvider);
    final me = await repo.currentMember();
    final session = ref.read(sessionProvider);
    if (me == null || session == null) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final name = _name.text.trim().isEmpty ? 'আমার দল' : _name.text.trim();
      await repo.setSetting(AmolRepository.groupNameKey, name);
      ref.invalidate(groupNameProvider);
      final provisioned = await ref
          .read(syncServiceProvider)
          .provision(title: name, mode: 'group', ownerEmail: session.email);
      ref.invalidate(spreadsheetIdProvider);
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
      ref.invalidate(membersProvider);
      ref.invalidate(invitesProvider);
      if (!mounted) return;
      setState(
        () => _message = outcome.ok
            ? t(context, 'group.createdSynced')
            : '${t(context, 'group.createdSyncFailed')}: ${outcome.error}',
      );
    } catch (e) {
      if (mounted) setState(() => _message = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _InvitePanel extends ConsumerStatefulWidget {
  const _InvitePanel();

  @override
  ConsumerState<_InvitePanel> createState() => _InvitePanelState();
}

class _InvitePanelState extends ConsumerState<_InvitePanel> {
  String? _link;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final invitesAsync = ref.watch(invitesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          t(context, 'group.inviteHint'),
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: PaperPalette.inkSoft),
        ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          onPressed: _busy ? null : _create,
          icon: const Icon(Icons.link),
          label: Text(
            _busy
                ? t(context, 'group.creating')
                : t(context, 'group.createInviteLink'),
          ),
        ),
        if (_link != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: SelectableText(
                    _link!,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: t(context, 'group.copyLink'),
                  icon: const Icon(Icons.copy),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: _link!));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(t(context, 'group.linkCopied'))),
                    );
                  },
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        AsyncView<List<Invite>>(
          value: invitesAsync,
          data: (invites) => Column(
            children: invites
                .map(
                  (invite) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.mail_outline),
                    title: Text(
                      '${invite.status == 'active' ? t(context, 'group.inviteActive') : t(context, 'group.inviteRevoked')} • ${t(context, 'group.uses')} ${numberIn(context, invite.uses)}/${numberIn(context, invite.maxUses)}',
                    ),
                    subtitle: Text(
                      '${t(context, 'group.expiryPrefix')}: ${dateIn(context, invite.expiresAt)}',
                    ),
                    trailing: invite.status == 'active'
                        ? TextButton(
                            onPressed: () async {
                              await ref
                                  .read(repositoryProvider)
                                  .revokeInvite(invite.inviteId);
                              ref.invalidate(invitesProvider);
                            },
                            child: Text(t(context, 'group.revoke')),
                          )
                        : null,
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Future<void> _create() async {
    final repo = ref.read(repositoryProvider);
    final me = await repo.currentMember();
    if (me == null) return;
    setState(() => _busy = true);
    final issued = await repo.issueInvite(createdBy: me.memberId);
    final sheetId = await repo.getSetting(AmolRepository.spreadsheetIdKey);
    final groupId = await repo.getSetting(AmolRepository.groupIdKey) ?? 'local';
    setState(() {
      _busy = false;
      // The sheet id rides along in the link so a new member's app can pull
      // the workbook (and validate this token) after the admin grants access.
      _link = sheetId != null && sheetId.isNotEmpty
          ? 'https://amolnama.app/join?sheet=$sheetId&invite=${issued.token}'
          : 'https://amolnama.app/join?group=$groupId&invite=${issued.token}';
    });
    ref.invalidate(invitesProvider);
    attemptAutoSync(ref);
    ref.invalidate(invitesProvider);
  }
}

final invitesProvider = FutureProvider<List<Invite>>(
  (ref) => ref.watch(repositoryProvider).invites(),
);

class _PendingTile extends ConsumerWidget {
  const _PendingTile({required this.member});

  final Member member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: PremiumCard(
        color: PaperPalette.cream,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  backgroundColor: PaperPalette.cardWhite,
                  child: Text(
                    member.displayName.characters.first,
                    style: const TextStyle(
                      color: PaperPalette.emerald,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        member.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        member.email,
                        style: const TextStyle(
                          color: PaperPalette.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                TextButton(
                  onPressed: () async {
                    await ref.read(repositoryProvider).rejectMember(member);
                    ref.invalidate(membersProvider);
                  },
                  child: Text(t(context, 'group.reject')),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () async {
                    final repo = ref.read(repositoryProvider);
                    final sheetId = await repo.getSetting(
                      AmolRepository.spreadsheetIdKey,
                    );
                    final sync = ref.read(syncServiceProvider);
                    if (sheetId != null) {
                      await sync.grantMemberAccess(
                        spreadsheetId: sheetId,
                        email: member.email,
                      );
                    }
                    await repo.approveMember(member);
                    ref.invalidate(membersProvider);
                  },
                  child: Text(t(context, 'group.approve')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberTile extends ConsumerWidget {
  const _MemberTile({required this.member, required this.isSelf});

  final Member member;
  final bool isSelf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: PremiumCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              backgroundColor: PaperPalette.softSage,
              child: Text(
                member.displayName.characters.first,
                style: const TextStyle(
                  color: PaperPalette.emerald,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    member.displayName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${member.email} • ${member.isAdmin ? t(context, 'settings.admin') : t(context, 'settings.member')}',
                    style: const TextStyle(
                      color: PaperPalette.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (!isSelf)
              PopupMenuButton<String>(
                onSelected: (value) async {
                  final repo = ref.read(repositoryProvider);
                  final sheetId = await repo.getSetting(
                    AmolRepository.spreadsheetIdKey,
                  );
                  final sync = ref.read(syncServiceProvider);
                  if (value == 'remove') {
                    if (sheetId != null) {
                      await sync.revokeMemberAccess(
                        spreadsheetId: sheetId,
                        email: member.email,
                      );
                    }
                    await repo.removeMember(member);
                  } else if (value == 'admin') {
                    await repo.changeRole(member, 'admin');
                  } else if (value == 'member') {
                    await repo.changeRole(member, 'member');
                  }
                  ref.invalidate(membersProvider);
                },
                itemBuilder: (context) => <PopupMenuEntry<String>>[
                  PopupMenuItem(
                    value: 'admin',
                    child: Text(t(context, 'group.makeAdmin')),
                  ),
                  PopupMenuItem(
                    value: 'member',
                    child: Text(t(context, 'group.makeMember')),
                  ),
                  PopupMenuItem(
                    value: 'remove',
                    child: Text(t(context, 'group.removeMember')),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _JoinRequestPanel extends ConsumerStatefulWidget {
  const _JoinRequestPanel();

  @override
  ConsumerState<_JoinRequestPanel> createState() => _JoinRequestPanelState();
}

class _JoinRequestPanelState extends ConsumerState<_JoinRequestPanel> {
  final TextEditingController _link = TextEditingController();
  String? _message;
  bool _busy = false;

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PaperSection(
      title: t(context, 'group.joinTitle'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            t(context, 'group.joinHint'),
            style: TextStyle(color: PaperPalette.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _link,
            decoration: InputDecoration(
              labelText: t(context, 'group.joinLinkLabel'),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: _busy ? null : _join,
            child: Text(
              _busy
                  ? t(context, 'group.joining')
                  : t(context, 'group.joinButton'),
            ),
          ),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _message!,
                style: const TextStyle(color: PaperPalette.textSecondary),
              ),
            ),
        ],
      ),
    );
  }

  void _invalidateGroupData() {
    ref.invalidate(membersProvider);
    ref.invalidate(invitesProvider);
    ref.invalidate(spreadsheetIdProvider);
    ref.invalidate(pendingSyncCountProvider);
    ref.invalidate(dayViewProvider(ref.read(selectedDateProvider)));
    ref.invalidate(historyEventsProvider);
    ref.invalidate(analyticsProvider);
    ref.invalidate(homeRecentProvider);
  }

  Future<void> _join() async {
    // Capture localized texts up front: the method awaits several times and
    // must not touch BuildContext afterwards.
    final invalidLinkText = t(context, 'group.joinInvalidLink');
    final expiredText = t(context, 'group.linkExpired');
    final readFailedText = t(context, 'group.joinReadFailed');
    final askAccessText = t(context, 'group.askAdminAccess');
    final tryAgainText = t(context, 'group.tryAgain');
    final alreadyMemberText = t(context, 'group.alreadyMember');
    final sentSyncedText = t(context, 'group.requestSentSynced');
    final requestCreatedText = t(context, 'group.requestCreated');
    final tellAdminText = t(context, 'group.tellAdminGmail');
    final afterAccessText = t(context, 'group.afterAccessSync');
    final sentOnlyText = t(context, 'group.requestSentOnly');
    final repo = ref.read(repositoryProvider);
    final me = await repo.currentMember();
    if (me == null) return;
    final raw = _link.text.trim();
    final sheetId = RegExp(r'sheet=([A-Za-z0-9_-]+)').firstMatch(raw)?.group(1);
    final token =
        RegExp(r'invite=([A-Za-z0-9]+)').firstMatch(raw)?.group(1) ??
        (raw.isNotEmpty && !raw.contains(' ') && !raw.contains('=')
            ? raw
            : null);
    if (token == null || token.isEmpty) {
      setState(() => _message = invalidLinkText);
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    // Joining is user-initiated: allow Google's scope-consent prompt here so
    // a restored session without cached tokens can still read the sheet
    // (instead of failing 401 before Drive permissions are even checked).
    final api = ref.read(workbookApiProvider);
    api.setInteractiveAuth(true);
    try {
      var targetSheet = sheetId;
      if (sheetId != null) {
        final previousSheet = await repo.getSetting(
          AmolRepository.spreadsheetIdKey,
        );
        // Pull invites/members first (no push yet: we may not have write
        // access until the admin approves + grants Drive permission).
        // Only point this phone at the group sheet after the pull succeeds,
        // so a failed join never hijacks the personal sync target.
        final pullOutcome = await ref
            .read(syncServiceProvider)
            .sync(spreadsheetId: sheetId, push: false);
        if (!pullOutcome.ok) {
          setState(
            () => _message =
                '$readFailedText (${pullOutcome.error}). '
                '$askAccessText: ${me.email} — '
                '$tryAgainText',
          );
          return;
        }
        await repo.setSetting(AmolRepository.spreadsheetIdKey, sheetId);
        await repo.setSetting(AmolRepository.modeKey, 'group');
        ref.invalidate(spreadsheetIdProvider);
        _invalidateGroupData();
        // Re-join guard: already approved in THIS sheet (the row now came
        // from the sheet pull above, and this phone already pointed here).
        final membersNow = await repo.members();
        if (previousSheet == sheetId &&
            membersNow.any((m) => m.memberId == me.memberId && m.isActive)) {
          setState(() => _message = alreadyMemberText);
          return;
        }
      } else {
        targetSheet = await repo.getSetting(AmolRepository.spreadsheetIdKey);
      }
      await repo.requestJoin(
        token: token,
        email: me.email,
        displayName: me.displayName,
        memberId: me.memberId,
      );
      ref.invalidate(membersProvider);
      ref.invalidate(invitesProvider);
      // Move everything already on this phone into the group sheet. Until
      // the admin grants write access this stays queued and retries later.
      final includeNotes =
          (await repo.getSetting(AmolRepository.privateNotesKey)) != 'true';
      await repo.enqueueAllLocalData(includeNotes: includeNotes);
      String message;
      if (targetSheet != null && targetSheet.isNotEmpty) {
        final outcome = await ref
            .read(syncServiceProvider)
            .sync(spreadsheetId: targetSheet);
        _invalidateGroupData();
        message = outcome.ok
            ? sentSyncedText
            : '$requestCreatedText $tellAdminText (${me.email}) — $afterAccessText';
      } else {
        message = sentOnlyText;
      }
      if (mounted) setState(() => _message = message);
    } catch (e) {
      if (mounted) {
        setState(() {
          final raw = e.toString().replaceFirst('Bad state: ', '');
          _message = raw.contains('সঠিক নয়')
              ? invalidLinkText
              : raw.contains('মেয়াদ শেষ')
              ? expiredText
              : raw;
        });
      }
    } finally {
      api.setInteractiveAuth(false);
      if (mounted) setState(() => _busy = false);
    }
  }
}
