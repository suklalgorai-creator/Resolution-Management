import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/app_error_mapper.dart';
import '../../features/daily_accountability/domain/entities/task_generation_result.dart';
import '../../features/resolutions/presentation/providers/resolution_providers.dart';
import 'accountability_execution_providers.dart';

enum AppSyncStatus { idle, syncing, succeeded, failed }

/// Immutable synchronization lifecycle state exposed for retry-safe startup
/// and resume synchronization (`P1-3`).
final class AppSyncState {
  const AppSyncState({
    required this.status,
    this.lastResult,
    this.errorMessage,
    this.attemptCount = 0,
  });

  const AppSyncState.idle()
    : status = AppSyncStatus.idle,
      lastResult = null,
      errorMessage = null,
      attemptCount = 0;

  final AppSyncStatus status;
  final TaskGenerationResult? lastResult;
  final String? errorMessage;
  final int attemptCount;

  bool get hasFailed => status == AppSyncStatus.failed;
  bool get hasSucceeded => status == AppSyncStatus.succeeded;

  AppSyncState copyWith({
    AppSyncStatus? status,
    TaskGenerationResult? lastResult,
    String? errorMessage,
    bool clearError = false,
    int? attemptCount,
  }) {
    return AppSyncState(
      status: status ?? this.status,
      lastResult: lastResult ?? this.lastResult,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      attemptCount: attemptCount ?? this.attemptCount,
    );
  }
}

/// Retry-safe, single-flight controller orchestrating timezone resolution and
/// rolling task generation across app startup and lifecycle resume (`P1-3`).
final class AppSyncController extends Notifier<AppSyncState> {
  Future<AppSyncState>? _inFlight;

  @override
  AppSyncState build() => const AppSyncState.idle();

  Future<AppSyncState> triggerStartupSync() => _runSync(isResume: false);

  Future<AppSyncState> triggerResumeSync() => _runSync(isResume: true);

  Future<AppSyncState> _runSync({required bool isResume}) {
    final existing = _inFlight;
    if (existing != null) {
      return existing;
    }

    final future = _executeSync(isResume: isResume);
    _inFlight = future;
    return future;
  }

  Future<AppSyncState> _executeSync({required bool isResume}) async {
    if (ref.mounted) {
      state = state.copyWith(status: AppSyncStatus.syncing, clearError: true);
    }

    try {
      final tzCoordinator = ref.read(appTimezoneCoordinatorProvider);
      if (isResume) {
        await tzCoordinator.refresh();
      } else {
        await tzCoordinator.initializeIfNeeded();
      }

      await ref.read(rolloverMissedTasksProvider).rolloverOverdueTasks();

      final result = await ref
          .read(taskGenerationCoordinatorProvider)
          .synchronizeWindow();

      final nextState = AppSyncState(
        status: AppSyncStatus.succeeded,
        lastResult: result,
        attemptCount: state.attemptCount + 1,
      );
      if (ref.mounted) {
        state = nextState;
      }
      return nextState;
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'resolution_assistant/sync',
          context: ErrorDescription(
            isResume
                ? 'while synchronizing daily tasks on app resume'
                : 'while synchronizing daily tasks on app startup',
          ),
        ),
      );
      final safeMessage = AppErrorMapper.toUserMessage(error);
      final failedState = AppSyncState(
        status: AppSyncStatus.failed,
        lastResult: state.lastResult,
        errorMessage: safeMessage,
        attemptCount: state.attemptCount + 1,
      );
      if (ref.mounted) {
        state = failedState;
      }
      return failedState;
    } finally {
      _inFlight = null;
    }
  }
}

final appSyncControllerProvider =
    NotifierProvider<AppSyncController, AppSyncState>(AppSyncController.new);
