import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/preferences/app_preferences.dart';

/// Persistent first-launch gate backed synchronously by preloaded [AppPreferencesStore].
final class OnboardingGateNotifier extends Notifier<bool> {
  bool _isCompleting = false;
  bool _draftCleanupPending = false;

  bool get hasPendingDraftCleanup => _draftCleanupPending;

  @override
  bool build() {
    _isCompleting = false;
    _draftCleanupPending = false;
    try {
      return ref.watch(appPreferencesStoreProvider).getOnboardingCompleted();
    } catch (_) {
      return false;
    }
  }

  /// Persists completion BEFORE flipping router state; clears draft IDs only
  /// after completion succeeds so cleanup errors never block `/today`.
  Future<bool> completeOnboarding() async {
    if (state) {
      if (_draftCleanupPending) {
        await retryDraftCleanup();
      }
      return false;
    }
    if (_isCompleting) return false;

    _isCompleting = true;
    try {
      final prefs = ref.read(appPreferencesStoreProvider);
      await prefs.setOnboardingCompleted(true);
      state = true;
      await _tryClearDraftIds(prefs);
      return true;
    } finally {
      _isCompleting = false;
    }
  }

  /// Retries clearing stale onboarding draft keys if post-completion cleanup failed.
  Future<bool> retryDraftCleanup() async {
    return _tryClearDraftIds(ref.read(appPreferencesStoreProvider));
  }

  Future<bool> _tryClearDraftIds(AppPreferencesStore prefs) async {
    try {
      await prefs.clearOnboardingDraftIds();
      _draftCleanupPending = false;
      return true;
    } catch (_) {
      _draftCleanupPending = true;
      return false;
    }
  }
}

final onboardingCompletedProvider =
    NotifierProvider<OnboardingGateNotifier, bool>(OnboardingGateNotifier.new);
