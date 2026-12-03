import '../../../../core/utils/local_date.dart';
import '../entities/resolution.dart';

/// Deterministic Home Dashboard priority ranker (`01-prd` §9.2, `03-technical-spec` §3).
/// Never mutates `Resolution.priority` (`BR-12`).
final class ResolutionPriorityRanker {
  const ResolutionPriorityRanker();

  /// Returns active resolutions sorted by:
  /// 1. User priority (`High` > `Medium` > `Low`)
  /// 2. Dated before Ongoing (`endDate != null`)
  /// 3. Earliest deadline (`endDate - today` ascending; overdue first)
  /// 4. Earliest `createdAtUtcMillis` ascending
  /// 5. Lexicographical `id` ascending
  List<Resolution> rankActive(
    Iterable<Resolution> resolutions, {
    required LocalDate today,
  }) {
    final active = resolutions
        .where((r) => r.status == ResolutionStatus.active)
        .toList(growable: false);

    active.sort((a, b) => compareActive(a, b, today: today));
    return active;
  }

  Resolution? topPriorityForDashboard(
    Iterable<Resolution> resolutions, {
    required LocalDate today,
  }) {
    final ranked = rankActive(resolutions, today: today);
    return ranked.isEmpty ? null : ranked.first;
  }

  int compareActive(Resolution a, Resolution b, {required LocalDate today}) {
    final priorityCmp = a.priority.sortRank.compareTo(b.priority.sortRank);
    if (priorityCmp != 0) return priorityCmp;

    final aHasDeadline = a.endDate != null;
    final bHasDeadline = b.endDate != null;
    if (aHasDeadline != bHasDeadline) {
      return aHasDeadline ? -1 : 1;
    }

    if (aHasDeadline && bHasDeadline) {
      final aDays = a.endDate!.differenceInDays(today);
      final bDays = b.endDate!.differenceInDays(today);
      final deadlineCmp = aDays.compareTo(bDays);
      if (deadlineCmp != 0) return deadlineCmp;
    }

    final createdCmp = a.createdAtUtcMillis.compareTo(b.createdAtUtcMillis);
    if (createdCmp != 0) return createdCmp;

    return a.id.compareTo(b.id);
  }
}
