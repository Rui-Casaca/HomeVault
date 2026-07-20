import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../data/onboarding_controller.dart';

/// First-launch welcome / orientation. Intentionally informational and
/// non-blocking: it explains the app and finishes by marking onboarding done
/// and entering the app. Security and Drive are configured later from Settings,
/// so nothing here can leave the user stuck.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    Future<void> finish() async {
      await ref.read(onboardingCompletedProvider.notifier).complete();
      if (context.mounted) context.go('/dashboard');
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppConstants.spacingL),
                children: [
                  const SizedBox(height: AppConstants.spacingL),
                  Center(
                    child: Icon(Icons.shield_moon_outlined,
                        size: 72, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  Text(l10n.onboardingWelcomeTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall),
                  const SizedBox(height: AppConstants.spacingS),
                  Text(
                    l10n.onboardingWelcomeBody,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppConstants.spacingXl),
                  _Step(
                    icon: Icons.home_work_outlined,
                    title: l10n.onboardingOrganiseTitle,
                    body: l10n.onboardingOrganiseBody,
                  ),
                  _Step(
                    icon: Icons.lock_outline,
                    title: l10n.onboardingLockTitle,
                    body: l10n.onboardingLockBody,
                  ),
                  _Step(
                    icon: Icons.backup_outlined,
                    title: l10n.onboardingBackupsTitle,
                    body: l10n.onboardingBackupsBody,
                  ),
                  _Step(
                    icon: Icons.cloud_outlined,
                    title: l10n.onboardingDriveTitle,
                    body: l10n.onboardingDriveBody,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppConstants.spacingL),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: finish,
                  child: Text(l10n.onboardingGetStarted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingL),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
          ),
          const SizedBox(width: AppConstants.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(body, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
