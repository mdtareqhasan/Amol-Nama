import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/strings.dart';
import '../../core/theme/paper_theme.dart';
import '../../data/remote/sync_service.dart';
import '../../data/remote/workbook_api.dart';
import '../../data/repository/amol_repository.dart';
import '../../domain/analytics/analytics_engine.dart';
import '../../domain/models.dart';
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
            const Text(
              'একসাথে ভালো কাজের পথে।',
              style: TextStyle(fontSize: 12, color: PaperPalette.textSecondary),
            ),
          ],
        ),
        actions: <Widget>[
          if (me?.isAdmin ?? false)
            IconButton(
              tooltip: 'দলের নাম বদলান',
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
                            label: 'দলের সম্পন্নের হার',
                            value: bnPercent(summary.completionRate),
                            accent: true,
                          ),
                        ),
                        SizedBox(
                          width: 170,
                          child: StatTile(
                            label: 'সক্রিয় সদস্য',
                            value: bnNumber(active.length),
                          ),
                        ),
                        SizedBox(
                          width: 170,
                          child: StatTile(
                            label: 'অপেক্ষমাণ',
                            value: bnNumber(pending.length),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    PaperSection(
                      title: 'সদস্যদের অগ্রগতি',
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
                                  '${bnNumber(stat.successes)}/${bnNumber(stat.expected)} সম্পন্ন',
                                ),
                                trailing: Text(
                                  bnPercent(stat.rate),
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
                const PaperSection(
                  title: 'Google সংযোগ',
                  child: _GoogleGatePanel(),
                )
              else if (spreadsheetId == null)
                const PaperSection(
                  title: 'দল তৈরি করুন',
                  child: _CreateGroupPanel(),
                ),
              if ((me?.isAdmin ?? false) && spreadsheetId != null) ...<Widget>[
                PaperSection(title: 'আমন্ত্রণ', child: const _InvitePanel()),
                if (pending.isNotEmpty)
                  PaperSection(
                    title: 'অনুমোদনের অপেক্ষায়',
                    child: Column(
                      children: pending
                          .map((m) => _PendingTile(member: m))
                          .toList(),
                    ),
                  ),
              ],
              PaperSection(
                title: 'আমার প্রোফাইল',
                child: me == null
                    ? const Text('সাইন-ইন করা হয়নি।')
                    : ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.person_outline),
                        title: Text(me.displayName),
                        subtitle: Text(
                          '${me.email} • ${me.role == 'admin' ? 'প্রশাসক' : 'সদস্য'}',
                        ),
                        trailing: TextButton(
                          onPressed: () => ref
                              .read(reportMemberProvider.notifier)
                              .set(me.memberId),
                          child: const Text('নিজের তথ্য'),
                        ),
                      ),
              ),
              if (me?.isAdmin ?? false)
                PaperSection(
                  title: 'সদস্য ব্যবস্থাপনা',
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
        title: const Text('দলের নাম'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'দলের নাম'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('বাতিল'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('সংরক্ষণ'),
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
  return await repo.getSetting(AmolRepository.groupNameKey) ?? 'আমার দল';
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
          const Text(
            'দল ব্যবহার করতে Gmail দিয়ে সংযোগ করুন। ব্যক্তিগত আমল ট্র্যাকিংয়ের জন্য কোনো লগইন লাগবে না — সেটা এই ফোনেই থাকে।',
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _busy ? null : _connect,
            icon: const Icon(Icons.login),
            label: Text(_busy ? 'সংযোগ হচ্ছে...' : 'Gmail দিয়ে সংযোগ করুন'),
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
          const Text(
            'নতুন Google Sheet তৈরি হবে আপনার Drive-এ। এই ফোনে আগের সব আমল, লগ ও নোট শীটে sync হয়ে যাবে।',
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'দলের নাম'),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _busy ? null : _create,
            icon: const Icon(Icons.cloud_upload_outlined),
            label: Text(_busy ? 'তৈরি হচ্ছে...' : 'দল তৈরি করুন'),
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
            ? 'দল তৈরি হয়েছে — সব ডেটা শীটে sync হয়েছে।'
            : 'দল তৈরি হয়েছে, কিন্তু sync ব্যর্থ হয়েছে: ${outcome.error}',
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
          'লিংকটি সদস্যের অ্যাপে পাঠান। প্রথমে সদস্যের Gmail-এ এই Sheet-এর access দিন (Drive থেকে Share), তারপর সদস্য লিংক পেস্ট করে যোগের অনুরোধ পাঠাবে — আপনি এখান থেকে অনুমোদন করলেই writer access দেওয়া হবে।',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: PaperPalette.inkSoft),
        ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          onPressed: _busy ? null : _create,
          icon: const Icon(Icons.link),
          label: Text(_busy ? 'তৈরি হচ্ছে...' : 'আমন্ত্রণ লিংক তৈরি করুন'),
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
                  tooltip: 'লিংক কপি করুন',
                  icon: const Icon(Icons.copy),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: _link!));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('আমন্ত্রণ লিংক কপি হয়েছে')),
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
                      '${invite.status == 'active' ? 'সক্রিয়' : 'বাতিল'} • ব্যবহার ${bnNumber(invite.uses)}/${bnNumber(invite.maxUses)}',
                    ),
                    subtitle: Text('মেয়াদ: ${bnDate(invite.expiresAt)}'),
                    trailing: invite.status == 'active'
                        ? TextButton(
                            onPressed: () async {
                              await ref
                                  .read(repositoryProvider)
                                  .revokeInvite(invite.inviteId);
                              ref.invalidate(invitesProvider);
                            },
                            child: const Text('বাতিল'),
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
                  child: const Text('প্রত্যাখ্যান'),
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
                  child: const Text('অনুমোদন'),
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
                    '${member.email} • ${member.isAdmin ? 'প্রশাসক' : 'সদস্য'}',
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
                itemBuilder: (context) => const <PopupMenuEntry<String>>[
                  PopupMenuItem(value: 'admin', child: Text('প্রশাসক করুন')),
                  PopupMenuItem(value: 'member', child: Text('সদস্য করুন')),
                  PopupMenuItem(value: 'remove', child: Text('সরিয়ে দিন')),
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
      title: 'আমন্ত্রণ লিংক দিয়ে যোগ দিন',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'প্রশাসকের পাঠানো আমন্ত্রণ লিংকটি এখানে পেস্ট করুন। যোগ হলে আপনার ফোনের সব আমল ও লগ দলের Sheet-এ sync হবে।',
            style: TextStyle(color: PaperPalette.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _link,
            decoration: const InputDecoration(labelText: 'আমন্ত্রণ লিংক / কোড'),
          ),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: _busy ? null : _join,
            child: Text(_busy ? 'যোগ দেওয়া হচ্ছে...' : 'যোগ দেওয়ার অনুরোধ'),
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
      setState(() => _message = 'সঠিক আমন্ত্রণ লিংক বা কোড দিন।');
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
                'শীটটি পড়া যায়নি (${pullOutcome.error})। প্রশাসককে বলুন আপনার '
                'এই Gmail-এ Sheet-এর access দিতে: ${me.email} — তারপর আবার চেষ্টা করুন।',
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
          setState(() => _message = 'আপনি ইতিমধ্যে এই দলের সদস্য।');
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
            ? 'যোগ দেওয়ার অনুরোধ পাঠানো হয়েছে এবং আপনার সব ডেটা শীটে sync হয়েছে। প্রশাসকের অনুমোদনের অপেক্ষায় থাকুন।'
            : 'অনুরোধ তৈরি হয়েছে। প্রশাসককে আপনার Gmail জানান (${me.email}) — তিনি access + অনুমোদন দিলে Settings থেকে আবার Sync করলেই সব ডেটা শীটে যাবে এবং তিনি অনুরোধটি দেখতে পাবেন।';
      } else {
        message = 'অনুরোধ তৈরি হয়েছে। প্রশাসকের অনুমোদনের অপেক্ষায় থাকুন।';
      }
      if (mounted) setState(() => _message = message);
    } catch (e) {
      if (mounted) {
        setState(() => _message = e.toString().replaceFirst('Bad state: ', ''));
      }
    } finally {
      api.setInteractiveAuth(false);
      if (mounted) setState(() => _busy = false);
    }
  }
}

/// Small helper used by the settings screen to show workbook status.
String workbookStatusLabel(String? spreadsheetId, WorkbookApi api) {
  if (spreadsheetId == null) return 'এখনো কোনো Google Sheet সংযুক্ত নেই';
  return api is GoogleWorkbookApi
      ? 'Google Sheet সংযুক্ত আছে'
      : 'ডেমো মোড (স্থানীয় কপি)';
}
