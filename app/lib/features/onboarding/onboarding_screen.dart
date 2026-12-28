import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/localization.dart';
import '../../core/theme/paper_theme.dart';
import '../../data/repository/amol_repository.dart';
import '../common/islamic_art.dart';
import '../common/localized_text.dart';
import '../common/paper_widgets.dart';

/// First-run screen: pick the language, explain where data lives, then either
/// connect Google or start offline with the default amol already in place.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final TextEditingController _name = TextEditingController(
    text: 'আমার আমলনামা',
  );
  bool _includeSpiritual = true;
  bool _includeNegative = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = ref.watch(languageProvider);
    return Scaffold(
      body: IslamicBackground(
        patternOpacity: 0.04,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: <Widget>[
              Stack(
                alignment: Alignment.topCenter,
                children: <Widget>[
                  CustomPaint(
                    size: const Size(220, 260),
                    painter: const ArchPainter(),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 26),
                    child: Image.asset(
                      'assets/images/mosque_hero.png',
                      width: 200,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) =>
                          const MosqueArt(width: 210, height: 140),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                t(context, 'onboarding.hello'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: PaperPalette.deepForest,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t(context, 'onboarding.intro'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: PaperPalette.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                t(context, 'onboarding.language'),
                style: Theme.of(context).textTheme.titleSmall,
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
              const SizedBox(height: 16),
              _Bullet(
                icon: Icons.cloud_outlined,
                text: t(context, 'onboarding.pointStorage'),
              ),
              _Bullet(
                icon: Icons.wifi_off_outlined,
                text: t(context, 'onboarding.pointOffline'),
              ),
              _Bullet(
                icon: Icons.groups_outlined,
                text: t(context, 'onboarding.pointGroup'),
              ),
              const SizedBox(height: 20),
              _FeatureCard(
                image: 'assets/images/onboarding_amol.png',
                icon: Icons.checklist_outlined,
                title: t(context, 'onboarding.slide1Title'),
                description: t(context, 'onboarding.slide1Desc'),
              ),
              const SizedBox(height: 10),
              _FeatureCard(
                image: 'assets/images/onboarding_progress.png',
                icon: Icons.insights_outlined,
                title: t(context, 'onboarding.slide2Title'),
                description: t(context, 'onboarding.slide2Desc'),
              ),
              const SizedBox(height: 10),
              _FeatureCard(
                image: 'assets/images/onboarding_group.png',
                icon: Icons.groups_outlined,
                title: t(context, 'onboarding.slide3Title'),
                description: t(context, 'onboarding.slide3Desc'),
              ),
              const SizedBox(height: 20),
              const SizedBox(height: 20),
              TextField(
                controller: _name,
                decoration: InputDecoration(
                  labelText: t(context, 'onboarding.yourName'),
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _includeSpiritual,
                title: Text(t(context, 'onboarding.includeSpiritual')),
                subtitle: Text(t(context, 'onboarding.includeSpiritualHint')),
                onChanged: (v) => setState(() => _includeSpiritual = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _includeNegative,
                title: Text(t(context, 'onboarding.includeNegative')),
                subtitle: Text(t(context, 'onboarding.includeNegativeHint')),
                onChanged: (v) => setState(() => _includeNegative = v),
              ),
              if (_error != null) ErrorBanner(message: _error!),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _busy ? null : () => _start(connectGoogle: false),
                icon: const Icon(Icons.play_arrow),
                label: Text(
                  _busy
                      ? t(context, 'onboarding.preparing')
                      : t(context, 'onboarding.startOffline'),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _start(connectGoogle: true),
                icon: const Icon(Icons.login),
                label: Text(t(context, 'onboarding.startGoogle')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _start({required bool connectGoogle}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(repositoryProvider);
      var email = 'local@amolnama.app';
      var displayName = _name.text.trim().isEmpty ? 'আমি' : _name.text.trim();

      if (connectGoogle) {
        final session = await ref.read(googleAuthProvider).signIn();
        ref.read(sessionProvider.notifier).set(session);
        ref.read(demoModeProvider.notifier).set(false);
        email = session.email;
        displayName = session.displayName;
        await repo.setSetting(AmolRepository.googleConnectedKey, 'true');
      }

      final member = await repo.ensureLocalMember(
        email: email,
        displayName: displayName,
      );
      final catalog = await ref.read(habitCatalogProvider.future);
      // Seeds the supplied amol sheet list plus the extra starter amol in one
      // pass, so the checklist is populated the moment onboarding finishes.
      await repo.importCatalog(
        catalog,
        ownerMemberId: member.memberId,
        includeSpiritual: _includeSpiritual,
        includeNegative: _includeNegative,
      );
      await repo.setSetting(
        AmolRepository.spiritualKey,
        _includeSpiritual.toString(),
      );
      await repo.setSetting(
        AmolRepository.modeKey,
        connectGoogle ? 'personal' : 'demo',
      );
      await repo.setSetting('onboarding.done', 'true');
      ref.invalidate(onboardingDoneProvider);
      ref.invalidate(currentMemberProvider);
      ref.invalidate(dayViewProvider(ref.read(selectedDateProvider)));
      widget.onDone();
    } catch (e) {
      if (mounted) {
        setState(() => _error = '${t(context, 'onboarding.preparing')}: $e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.image,
    required this.icon,
    required this.title,
    required this.description,
  });

  final String image;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              image,
              width: 78,
              height: 58,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 78,
                height: 58,
                color: PaperPalette.softSage,
                child: Icon(icon, color: PaperPalette.emerald, size: 28),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PaperPalette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: PaperPalette.emerald),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

final onboardingDoneProvider = FutureProvider<bool>((ref) async {
  return (await ref.watch(repositoryProvider).getSetting('onboarding.done')) ==
      'true';
});
