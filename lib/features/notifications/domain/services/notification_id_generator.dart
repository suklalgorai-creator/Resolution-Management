import 'dart:typed_data';

import '../../../../core/utils/local_date.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/notification_category.dart';
import 'notification_digest.dart';

/// Canonical logical identity of one scheduled notification occurrence.
///
/// Deliberately excludes fire time, timezone, quiet-hours disposition, title,
/// and body so schedule edits or deferrals preserve logical identity and safely
/// replace the prior OS notification via fingerprint mismatch.
final class NotificationLogicalIdentity {
  NotificationLogicalIdentity({
    required this.category,
    required this.sourceType,
    required this.sourceId,
    required this.logicalOccurrenceDate,
    this.slotIndex = 0,
    this.logicalVariant = defaultLogicalVariant,
  }) {
    validateOrThrow();
  }

  static const int maxSourceIdLength = 128;
  static const int maxVariantLength = 64;
  static const String defaultLogicalVariant = 'default';

  final NotificationCategory category;
  final NotificationSourceType sourceType;
  final String sourceId;
  final LocalDate logicalOccurrenceDate;
  final int slotIndex;
  final String logicalVariant;

  void validateOrThrow() {
    if (sourceType != category.expectedSourceType) {
      throw DomainValidationException(
        'Notification sourceType ${sourceType.storageKey} does not match '
        'category ${category.storageKey}.',
      );
    }
    final trimmedSourceId = sourceId.trim();
    if (trimmedSourceId.isEmpty ||
        trimmedSourceId != sourceId ||
        sourceId.length > maxSourceIdLength ||
        NotificationDigest.containsControlCharacters(sourceId)) {
      throw const DomainValidationException(
        'Notification sourceId must be a trimmed non-empty string up to 128 '
        'characters without control characters.',
      );
    }
    if (slotIndex < 0) {
      throw const DomainValidationException(
        'Notification slotIndex must be non-negative.',
      );
    }
    final trimmedVariant = logicalVariant.trim();
    if (trimmedVariant.isEmpty ||
        trimmedVariant != logicalVariant ||
        logicalVariant.length > maxVariantLength ||
        NotificationDigest.containsControlCharacters(logicalVariant)) {
      throw const DomainValidationException(
        'Notification logicalVariant must be a trimmed non-empty string up to '
        '64 characters without control characters.',
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationLogicalIdentity &&
          other.category == category &&
          other.sourceType == sourceType &&
          other.sourceId == sourceId &&
          other.logicalOccurrenceDate == logicalOccurrenceDate &&
          other.slotIndex == slotIndex &&
          other.logicalVariant == logicalVariant;

  @override
  int get hashCode => Object.hash(
    category,
    sourceType,
    sourceId,
    logicalOccurrenceDate,
    slotIndex,
    logicalVariant,
  );
}

/// Generated deterministic platform ID and opaque logical identity key.
final class NotificationIdentityToken {
  const NotificationIdentityToken({
    required this.notificationId,
    required this.logicalKey,
    required this.identity,
  });

  final int notificationId;
  final String logicalKey;
  final NotificationLogicalIdentity identity;
}

/// Deterministic, restart-stable 31-bit notification ID generator (`Phase 6.2`).
///
/// Maps a length-prefixed canonical UTF-8 identity tuple through SHA-256 into
/// `[1, 0x7FFFFFFF]` (reserving `0`).
///
/// **Collision risk & handling:** Folding a 256-bit digest into 31 positive bits
/// (`~2.15e9` values) has an expected birthday-paradox collision threshold near
/// `~54,000` distinct concurrent IDs. With bounded rolling planning horizons
/// (`<= 14` days), expected active IDs are small (`< 1,000`), making random
/// collision rare, yet still mathematically possible. Batch-dependent linear
/// probing is intentionally avoided because it makes IDs unstable across runs;
/// instead, callers must detect collisions within a planned batch and fail
/// safely with an explicit diagnostic rather than scheduling ambiguous IDs.
final class NotificationIdGenerator {
  const NotificationIdGenerator({
    Uint8List Function(List<int> input)? digestBuilder,
  }) : _digestBuilder = digestBuilder;

  static const String identityVersion = 'id_v1';
  static const String logicalKeyPrefix = 'lk1:';
  static const int minPlatformId = 1;
  static const int maxPlatformId = 0x7fffffff;

  static final RegExp _logicalKeyPattern = RegExp(r'^lk1:[0-9a-f]{32}$');

  final Uint8List Function(List<int> input)? _digestBuilder;

  static bool isValidPlatformId(int? id) =>
      id != null && id >= minPlatformId && id <= maxPlatformId;

  static bool isValidLogicalKey(String? value) =>
      value != null && _logicalKeyPattern.hasMatch(value);

  NotificationIdentityToken generate(NotificationLogicalIdentity identity) {
    identity.validateOrThrow();
    final canonicalBytes = NotificationDigest.encodeCanonicalTuple(<String>[
      identityVersion,
      identity.category.storageKey,
      identity.sourceType.storageKey,
      identity.sourceId,
      identity.logicalOccurrenceDate.toIsoString(),
      identity.slotIndex.toString(),
      identity.logicalVariant,
    ]);

    final digest = _digestBuilder != null
        ? _digestBuilder(canonicalBytes)
        : NotificationDigest.sha256Bytes(canonicalBytes);
    if (digest.length < 16) {
      throw const DomainValidationException(
        'Notification digest must produce at least 16 bytes.',
      );
    }

    final notificationId = _mapDigestToPositive31BitInt(digest);
    final hexDigest = _toHex(digest.sublist(0, 16));
    return NotificationIdentityToken(
      notificationId: notificationId,
      logicalKey: '$logicalKeyPrefix$hexDigest',
      identity: identity,
    );
  }

  static int _mapDigestToPositive31BitInt(Uint8List digest) {
    final view = ByteData.sublistView(digest);
    final usableWords = digest.length ~/ 4;
    for (var i = 0; i < usableWords; i++) {
      final candidate = view.getUint32(i * 4, Endian.big) & maxPlatformId;
      if (candidate >= minPlatformId) {
        return candidate;
      }
    }
    return minPlatformId;
  }

  static String _toHex(List<int> bytes) {
    final buffer = StringBuffer();
    for (final byte in bytes) {
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
