import 'package:flutter/material.dart';

import '../../core/localization.dart';
import '../../core/theme/paper_theme.dart';
import '../common/islamic_art.dart';

/// Premium splash / welcome screen shown while the app bootstraps.
///
/// Pure presentation: [controller] (owned by the startup gate in main.dart)
/// drives the gentle fade-in; when null the content is shown at full opacity.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.controller});

  /// Owned by the startup gate (4s). The content fades in over the first
  /// fifth of it, then holds; when null it is shown at full opacity.
  final AnimationController? controller;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  CurvedAnimation? _fade;

  @override
  void initState() {
    super.initState();
    final controller = widget.controller;
    if (controller != null) {
      _fade = CurvedAnimation(
        parent: controller,
        curve: const Interval(0, 0.2, curve: Curves.easeOut),
      );
    }
  }

  @override
  void dispose() {
    _fade?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = AppLanguage.of(context);
    final content = Stack(
      alignment: Alignment.center,
      children: <Widget>[
        // plain paper-white ground (the generated texture's fibre strokes
        // rendered as visible scratches at phone scale, so it stays out)
        const Positioned.fill(child: ColoredBox(color: PaperPalette.paperWhite)),
        const Positioned.fill(child: IslamicPattern(opacity: 0.04)),
        // large gold arch behind everything
        Positioned(
          top: 24,
          child: CustomPaint(
            size: const Size(300, 430),
            painter: const ArchPainter(),
          ),
        ),
        // crescent + lantern, top right
        const Positioned(
          top: 58,
          right: 26,
          child: CustomPaint(
            size: Size(84, 112),
            painter: CrescentLanternPainter(),
          ),
        ),
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SizedBox(height: 40),
              Image.asset(
                'assets/images/mosque_hero.png',
                width: 300,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) =>
                    const MosqueArt(width: 260, height: 170),
              ),
              const SizedBox(height: 18),
              Text(
                L10n.t('app.title', code) == 'আমলনামা'
                    ? 'AmolNama'
                    : L10n.t('app.title', code),
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: PaperPalette.deepForest,
                  fontSize: 40,
                  letterSpacing: 0.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                L10n.t('app.tagline', code),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: PaperPalette.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    height: 1,
                    width: 44,
                    color: PaperPalette.antiqueGold,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Icon(
                      Icons.auto_awesome_outlined,
                      size: 14,
                      color: PaperPalette.antiqueGold,
                    ),
                  ),
                  Container(
                    height: 1,
                    width: 44,
                    color: PaperPalette.antiqueGold,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: PaperPalette.emerald,
                  strokeWidth: 2.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final fade = _fade;
    if (fade == null) return content;
    return FadeTransition(opacity: fade, child: content);
  }
}
