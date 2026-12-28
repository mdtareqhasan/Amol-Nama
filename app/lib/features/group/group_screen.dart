import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/strings.dart';
import '../../core/theme/paper_theme.dart';
import '../../data/remote/workbook_api.dart';
import '../../data/repository/amol_repository.dart';
import '../../domain/analytics/analytics_engine.dart';
import '../../domain/models.dart';
import '../common/paper_widgets.dart';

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
              if (me?.isAdmin ?? false) ...<Widget>[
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
              const _JoinRequestPanel(),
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
          'লিংকটি শুধু যোগ দেওয়ার অনুরোধ জানায়। অনুমোদনের পর সদস্যের Gmail-এ Sheet-এর অনুমতি দেওয়া হয়।',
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
            child: SelectableText(
              _link!,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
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
    final groupId = await repo.getSetting(AmolRepository.groupIdKey) ?? 'local';
    setState(() {
      _busy = false;
      _link = 'https://amolnama.app/join?group=$groupId&invite=${issued.token}';
    });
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
  final TextEditingController _token = TextEditingController();
  String? _message;
  bool _busy = false;

  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PaperSection(
      title: 'আমন্ত্রণ লিংক দিয়ে যোগ দিন',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: _token,
            decoration: const InputDecoration(labelText: 'আমন্ত্রণ কোড'),
          ),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: _busy ? null : _join,
            child: Text(_busy ? 'পাঠানো হচ্ছে...' : 'যোগ দেওয়ার অনুরোধ'),
          ),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _message!,
                style: const TextStyle(color: PaperPalette.inkSoft),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _join() async {
    final repo = ref.read(repositoryProvider);
    final me = await repo.currentMember();
    if (me == null) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await repo.requestJoin(
        token: _token.text.trim(),
        email: me.email,
        displayName: me.displayName,
      );
      setState(
        () => _message =
            'অনুরোধ পাঠানো হয়েছে। প্রশাসক অনুমোদন করলে যোগ দিতে পারবেন।',
      );
      ref.invalidate(membersProvider);
    } catch (e) {
      setState(() => _message = e.toString().replaceFirst('Bad state: ', ''));
    } finally {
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
