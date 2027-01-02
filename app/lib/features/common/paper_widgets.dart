import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization.dart';
import '../../core/theme/paper_theme.dart';
import '../../domain/models.dart';
import '../reports/report_pdf_builder.dart';
import 'islamic_art.dart';

/// Shared premium building blocks (cards, sections, stats, states).

class PremiumCard extends StatelessWidget {
  const PremiumCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = PaperPalette.cardWhite,
    this.radius = 20,
    this.shadow = true,
    this.borderColor = PaperPalette.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double radius;
  final bool shadow;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
        boxShadow: shadow ? AppShadows.card : null,
      ),
      child: child,
    );
  }
}

/// Section heading with optional subtitle and trailing action. (The legacy
/// [PaperSection] name below forwards to the same design.)
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PaperPalette.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class PaperSection extends StatelessWidget {
  const PaperSection({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(title: title, subtitle: subtitle, trailing: trailing),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.detail,
    this.accent = false,
    this.icon,
  });

  final String label;
  final String value;
  final String? detail;
  final bool accent;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      color: accent ? PaperPalette.deepForest : PaperPalette.cardWhite,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    height: 1.2,
                    color: accent
                        ? PaperPalette.softSage
                        : PaperPalette.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (icon != null)
                Icon(
                  icon,
                  size: 18,
                  color: accent ? PaperPalette.softGold : PaperPalette.emerald,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              height: 1.15,
              fontWeight: FontWeight.w700,
              color: accent ? Colors.white : PaperPalette.textPrimary,
            ),
          ),
          if (detail != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              detail!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                height: 1.25,
                color: accent
                    ? PaperPalette.softSage
                    : PaperPalette.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Alias matching the redesign spec's naming.
typedef StatCard = StatTile;

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.ratio,
    this.size = 64,
    this.color = PaperPalette.emerald,
    this.trackColor,
  });

  final double ratio;
  final double size;
  final Color color;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final languageCode = AppLanguage.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: ratio.clamp(0, 1)),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => SizedBox(
              width: size,
              height: size,
              child: CircularProgressIndicator(
                value: value,
                strokeWidth: size * 0.11,
                backgroundColor: trackColor ?? PaperPalette.border,
                color: color,
                strokeCap: StrokeCap.round,
              ),
            ),
          ),
          Text(
            localizePercent(ratio, languageCode),
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Standard primary action (emerald, full-width friendly).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.expand = true,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = icon == null
        ? FilledButton(onPressed: onPressed, child: Text(label))
        : FilledButton.icon(
            onPressed: onPressed,
            icon: Icon(icon),
            label: Text(label),
          );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Standard secondary action (white/paper with thin border).
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.expand = true,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = icon == null
        ? OutlinedButton(onPressed: onPressed, child: Text(label))
        : OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon),
            label: Text(label),
          );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Greeting header used on the home dashboard: small salutation, bold name,
/// profile avatar and a notification bell.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.greeting,
    required this.name,
    this.avatarLabel,
    this.onBell,
    this.bellBadge = false,
    this.trailingAction,
  });

  final String greeting;
  final String name;
  final String? avatarLabel;
  final VoidCallback? onBell;
  final bool bellBadge;

  /// Optional replacement for the bell (e.g. the language switch on Home).
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        CircleAvatar(
          radius: 24,
          backgroundColor: PaperPalette.softSage,
          child: Text(
            (avatarLabel ?? name).characters.isEmpty
                ? 'আ'
                : (avatarLabel ?? name).characters.first,
            style: const TextStyle(
              color: PaperPalette.emerald,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                greeting,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: PaperPalette.textSecondary,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        if (trailingAction != null)
          trailingAction!
        else if (onBell != null)
          Container(
            decoration: BoxDecoration(
              color: PaperPalette.cardWhite,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: PaperPalette.border),
            ),
            child: IconButton(
              onPressed: onBell,
              icon: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  const Icon(
                    Icons.notifications_none_outlined,
                    color: PaperPalette.emerald,
                  ),
                  if (bellBadge)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: PaperPalette.antiqueGold,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.action,
  });

  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Stack(
              alignment: Alignment.center,
              children: <Widget>[
                CustomPaint(
                  size: const Size(150, 170),
                  painter: const ArchPainter(),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 42),
                  child: MosqueArt(width: 104, height: 72),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: PaperPalette.textSecondary,
              ),
            ),
            if (action != null) ...<Widget>[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Centered loading state with an optional message.
class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const CircularProgressIndicator(color: PaperPalette.emerald),
            if (message != null) ...<Widget>[
              const SizedBox(height: 14),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: PaperPalette.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8ECEA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PaperPalette.danger.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.error_outline, color: PaperPalette.danger),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: Text(L10n.t('common.retry', AppLanguage.of(context))),
            ),
        ],
      ),
    );
  }
}

class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () => const LoadingState(),
      error: (error, _) =>
          ErrorBanner(message: error.toString(), onRetry: onRetry),
    );
  }
}

String reportFileName({required bool blank, required DateTime date}) =>
    ReportPdfBuilder().fileName(blank: blank, date: date);

String statusColor(HabitStatus status) {
  switch (status) {
    case HabitStatus.done:
      return 'done';
    case HabitStatus.partial:
      return 'partial';
    default:
      return 'open';
  }
}
