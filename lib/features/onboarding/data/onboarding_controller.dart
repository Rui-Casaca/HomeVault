import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sync/drive/data/drive_config.dart';

const String _kOnboardingDone = 'onboarding.completed';

/// Tracks whether first-launch onboarding has been completed. Backed by the
/// already-resolved [sharedPreferencesProvider] so the router can read it
/// synchronously and redirect on first launch.
class OnboardingController extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(_kOnboardingDone) ?? false;
  }

  /// Marks onboarding as done. Safe to call more than once.
  Future<void> complete() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kOnboardingDone, true);
    state = true;
  }
}

final onboardingCompletedProvider =
    NotifierProvider<OnboardingController, bool>(OnboardingController.new);
