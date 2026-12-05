import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/glass_status_badge.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../../profile/presentation/providers/profile_providers.dart';

/// Step 5 of 7: Informational preview of daily check-in windows (no unapproved
/// global schedule persistence per Batch 7 decision #4).
class OnboardingOptionalScheduleStep extends StatelessWidget {
  const OnboardingOptionalScheduleStep({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Daily check-in rhythm', style: textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Your Today view keeps scheduled and flexible items clear across the day. Custom routine reminders are planned for the Notification Engine update.',
          style: textTheme.bodyMedium?.copyWith(color: glass.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        const _ScheduleWindowInfoCard(
          icon: Icons.wb_twilight_rounded,
          color: AppColors.accentOrange,
          title: 'Morning Rhythm',
          subtitle: '6:00 AM – 11:00 AM • Ideal for core daily habits',
        ),
        const SizedBox(height: AppSpacing.sm),
        _ScheduleWindowInfoCard(
          icon: Icons.wb_sunny_outlined,
          color: glass.completedTone.foreground,
          title: 'Afternoon Check-in',
          subtitle: '12:00 PM – 5:00 PM • Midday progress & partial logs',
        ),
        const SizedBox(height: AppSpacing.sm),
        _ScheduleWindowInfoCard(
          icon: Icons.nights_stay_outlined,
          color: glass.accentViolet,
          title: 'Evening Reflection',
          subtitle: '6:00 PM – 10:00 PM • Review attempts before midnight',
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          width: double.infinity,
          child: GlassPillButton(
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onPressed: onContinue,
          ),
        ),
      ],
    );
  }
}

/// Step 6 of 7: Read-only IANA timezone display + deferred notifications status.
class OnboardingTimezoneNotificationsStep extends StatelessWidget {
  const OnboardingTimezoneNotificationsStep({
    super.key,
    required this.tzInfo,
    required this.onContinue,
  });

  final ProfileTimezoneInfo tzInfo;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Timezone & Reminders', style: textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Daily dates and midnight boundaries use your device timezone automatically.',
          style: textTheme.bodyMedium?.copyWith(color: glass.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        LiquidGlassCard(
          accent: GlassAccent.blue,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  Text(
                    'Detected Timezone',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.accentBlue,
                    ),
                  ),
                  GlassStatusBadge(
                    label: tzInfo.isFallback ? 'UTC Fallback' : 'Detected',
                    icon: tzInfo.isFallback
                        ? Icons.warning_amber_rounded
                        : Icons.public_rounded,
                    tone: tzInfo.isFallback
                        ? glass.pausedTone
                        : glass.completedTone,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(tzInfo.humanLabel, style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'IANA identifier: ${tzInfo.ianaIdentifier}',
                style: textTheme.bodySmall?.copyWith(color: glass.textMuted),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Read-only device setting so streaks and daily tasks remain accurate offline.',
                style: textTheme.bodySmall?.copyWith(
                  color: glass.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LiquidGlassCard(
          accent: GlassAccent.violet,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.notifications_paused_outlined,
                color: glass.accentViolet,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Gentle Reminders', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Local reminder scheduling & permissions will arrive in the upcoming Notification Engine update.',
                      style: textTheme.bodySmall?.copyWith(
                        color: glass.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          width: double.infinity,
          child: GlassPillButton(
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onPressed: onContinue,
          ),
        ),
      ],
    );
  }
}

/// Step 7 of 7: Final summary built strictly from genuinely saved data.
class OnboardingSetupCompleteStep extends StatelessWidget {
  const OnboardingSetupCompleteStep({
    super.key,
    required this.savedResolutionTitle,
    required this.savedHabitTitle,
    required this.timezoneId,
    required this.isCompleting,
    required this.onGoToToday,
  });

  final String? savedResolutionTitle;
  final String? savedHabitTitle;
  final String timezoneId;
  final bool isCompleting;
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LiquidGlassCard(
          accent: GlassAccent.orange,
          useGradientBorder: true,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: glass.completedTone.background,
                  border: Border.all(
                    color: glass.completedTone.foreground.withValues(
                      alpha: 0.45,
                    ),
                  ),
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 34,
                  color: glass.completedTone.foreground,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                "You're ready to begin",
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Every attempt matters. Start again, keep moving, and build consistency.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: glass.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Divider(color: glass.headerBorderColor, height: 1),
              const SizedBox(height: AppSpacing.md),
              _SavedSummaryRow(
                icon: Icons.flag_rounded,
                color: AppColors.accentBlue,
                title: 'First Resolution',
                value: savedResolutionTitle ?? 'Skipped for now — add in Goals',
                isConfigured: savedResolutionTitle != null,
              ),
              const SizedBox(height: AppSpacing.sm),
              _SavedSummaryRow(
                icon: Icons.repeat_rounded,
                color: glass.completedTone.foreground,
                title: 'First Habit',
                value: savedHabitTitle ?? 'Skipped for now — add in Goals',
                isConfigured: savedHabitTitle != null,
              ),
              const SizedBox(height: AppSpacing.sm),
              _SavedSummaryRow(
                icon: Icons.public_rounded,
                color: glass.accentViolet,
                title: 'Device Timezone',
                value: timezoneId,
                isConfigured: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          width: double.infinity,
          child: GlassPillButton(
            label: isCompleting ? 'Finishing setup...' : 'Go to Today',
            icon: Icons.arrow_forward_rounded,
            onPressed: isCompleting ? null : onGoToToday,
          ),
        ),
      ],
    );
  }
}

class _ScheduleWindowInfoCard extends StatelessWidget {
  const _ScheduleWindowInfoCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.sm),
              color: color.withValues(alpha: 0.16),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: glass.textSecondary,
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

class _SavedSummaryRow extends StatelessWidget {
  const _SavedSummaryRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.isConfigured,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final bool isConfigured;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.labelMedium?.copyWith(color: glass.textMuted),
              ),
              Text(value, style: textTheme.bodyMedium),
            ],
          ),
        ),
        Icon(
          isConfigured
              ? Icons.check_circle_rounded
              : Icons.remove_circle_outline_rounded,
          size: 18,
          color: isConfigured
              ? glass.completedTone.foreground
              : glass.textMuted,
        ),
      ],
    );
  }
}
