import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/localization.dart';
import '../../core/theme/paper_theme.dart';
import '../analytics/analytics_screen.dart';
import '../group/group_screen.dart';
import '../history/history_screen.dart';
import '../home/home_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../references/references_screen.dart';
import '../reports/reports_screen.dart';
import '../settings/settings_screen.dart';
import '../suggestions/suggestions_screen.dart';
import '../today/today_screen.dart';

class _Destination {
  const _Destination({
    required this.path,
    required this.labelKey,
    required this.icon,
    required this.selectedIcon,
    required this.builder,
  });

  final String path;
  final String labelKey;
  final IconData icon;
  final IconData selectedIcon;
  final WidgetBuilder builder;

  String label(String languageCode) => L10n.t(labelKey, languageCode);
}

/// Every branch destination. Order matters: indices 0–3 are the primary
/// mobile bar items, 4–7 live under "More" on phones (all visible in the
/// wide navigation rail).
final List<_Destination> _destinations = <_Destination>[
  _Destination(
    path: '/home',
    labelKey: 'nav.home',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    builder: (_) => const HomeScreen(),
  ),
  _Destination(
    path: '/',
    labelKey: 'nav.today',
    icon: Icons.today_outlined,
    selectedIcon: Icons.today,
    builder: (_) => const TodayScreen(),
  ),
  _Destination(
    path: '/history',
    labelKey: 'nav.history',
    icon: Icons.history_outlined,
    selectedIcon: Icons.history,
    builder: (_) => const HistoryScreen(),
  ),
  _Destination(
    path: '/analytics',
    labelKey: 'nav.analytics',
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights,
    builder: (_) => const AnalyticsScreen(),
  ),
  _Destination(
    path: '/reports',
    labelKey: 'nav.reports',
    icon: Icons.picture_as_pdf_outlined,
    selectedIcon: Icons.picture_as_pdf,
    builder: (_) => const ReportsScreen(),
  ),
  _Destination(
    path: '/suggestions',
    labelKey: 'nav.suggestions',
    icon: Icons.lightbulb_outline,
    selectedIcon: Icons.lightbulb,
    builder: (_) => const SuggestionsScreen(),
  ),
  _Destination(
    path: '/group',
    labelKey: 'nav.group',
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups,
    builder: (_) => const GroupScreen(),
  ),
  _Destination(
    path: '/settings',
    labelKey: 'nav.settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    builder: (_) => const SettingsScreen(),
  ),
];

/// Branches shown directly in the mobile bar; the rest sit behind "More".
const int _primaryCount = 4;

/// Adaptive shell: floating premium bar on phones, navigation rail on
/// tablets/desktop. Branch state is preserved via [StatefulNavigationShell].
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _go(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  int get _mobileSelected => navigationShell.currentIndex < _primaryCount
      ? navigationShell.currentIndex
      : _primaryCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 720;
    final languageCode = ref.watch(languageProvider);

    if (!wide) {
      return Scaffold(
        body: navigationShell,
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(14, 4, 14, 12),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: PaperPalette.cardWhite,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: PaperPalette.border),
              boxShadow: AppShadows.floatingBar,
            ),
            child: Row(
              children: <Widget>[
                for (var i = 0; i < _primaryCount; i++)
                  _BarItem(
                    destination: _destinations[i],
                    languageCode: languageCode,
                    selected: _mobileSelected == i,
                    onTap: () => _go(i),
                  ),
                _BarItem(
                  destination: _Destination(
                    path: '/more',
                    labelKey: 'nav.more',
                    icon: Icons.more_horiz,
                    selectedIcon: Icons.more_horiz,
                    builder: (_) => const SizedBox.shrink(),
                  ),
                  languageCode: languageCode,
                  selected: _mobileSelected == _primaryCount,
                  onTap: () => _openMore(context),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: <Widget>[
          NavigationRail(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _go,
            labelType: NavigationRailLabelType.all,
            leading: const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Icon(Icons.menu_book, color: PaperPalette.emerald),
            ),
            destinations: _destinations
                .map(
                  (d) => NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label(languageCode)),
                  ),
                )
                .toList(),
          ),
          const VerticalDivider(width: 1, color: PaperPalette.border),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }

  void _openMore(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => MoreMenuSheet(
        onSelectBranch: (index) {
          Navigator.of(sheetContext).pop();
          _go(index);
        },
        onReferences: () {
          Navigator.of(sheetContext).pop();
          context.push('/references');
        },
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({
    required this.destination,
    required this.languageCode,
    required this.selected,
    required this.onTap,
  });

  final _Destination destination;
  final String languageCode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? PaperPalette.emerald : PaperPalette.textSecondary;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
              decoration: BoxDecoration(
                color: selected ? PaperPalette.softSage : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Icon(
                selected ? destination.selectedIcon : destination.icon,
                color: color,
                size: 22,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              destination.label(languageCode),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                height: 1.1,
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "More" sheet: every remaining destination (Reports, Suggestions,
/// References, Group, Settings). Branch indices match [_destinations].
class MoreMenuSheet extends ConsumerWidget {
  const MoreMenuSheet({
    super.key,
    required this.onSelectBranch,
    required this.onReferences,
  });

  final ValueChanged<int> onSelectBranch;
  final VoidCallback onReferences;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languageCode = ref.watch(languageProvider);
    final items = <({int? branch, _Destination item, VoidCallback onTap})>[
      for (var i = _primaryCount; i < _destinations.length; i++)
        (branch: i, item: _destinations[i], onTap: () => onSelectBranch(i)),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              L10n.t('nav.more', languageCode),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            for (final entry in items)
              ListTile(
                leading: Icon(entry.item.icon, color: PaperPalette.emerald),
                title: Text(entry.item.label(languageCode)),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: PaperPalette.textMuted,
                ),
                onTap: entry.onTap,
              ),
            ListTile(
              leading: const Icon(
                Icons.auto_stories_outlined,
                color: PaperPalette.emerald,
              ),
              title: Text(L10n.t('references.title', languageCode)),
              trailing: const Icon(
                Icons.chevron_right,
                color: PaperPalette.textMuted,
              ),
              onTap: onReferences,
            ),
          ],
        ),
      ),
    );
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/home',
    routes: <RouteBase>[
      GoRoute(
        path: '/onboarding',
        builder: (context, state) =>
            OnboardingScreen(onDone: () => context.go('/home')),
      ),
      GoRoute(
        path: '/references',
        builder: (context, state) => const ReferencesScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: <StatefulShellBranch>[
          for (final destination in _destinations)
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: destination.path,
                  builder: (context, state) => destination.builder(context),
                ),
              ],
            ),
        ],
      ),
    ],
  );
});
