import 'dart:convert';

import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/notification_category.dart';
import 'notification_digest.dart';
import 'notification_fingerprint.dart';
import 'notification_id_generator.dart';

/// Bounded, versioned, privacy-safe opaque payload stored with OS requests.
final class NotificationPayload {
  NotificationPayload({
    this.version = currentVersion,
    this.owner = expectedOwner,
    required this.category,
    required this.logicalKey,
    required this.disposition,
    required this.fingerprint,
  }) {
    validateOrThrow();
  }

  static const int currentVersion = 1;
  static const String expectedOwner = 'resolution_assistant';
  static const int maxEncodedLengthBytes = 256;

  final int version;
  final String owner;
  final NotificationCategory category;
  final String logicalKey;
  final NotificationDeliveryDisposition disposition;
  final String fingerprint;

  void validateOrThrow() {
    if (version != currentVersion) {
      throw DomainValidationException(
        'Unsupported NotificationPayload version: $version.',
      );
    }
    if (owner != expectedOwner) {
      throw DomainValidationException(
        'Invalid NotificationPayload owner: $owner.',
      );
    }
    if (!NotificationIdGenerator.isValidLogicalKey(logicalKey)) {
      throw const DomainValidationException(
        'Invalid NotificationPayload logicalKey.',
      );
    }
    if (!NotificationFingerprint.isValid(fingerprint)) {
      throw const DomainValidationException(
        'Invalid NotificationPayload fingerprint.',
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationPayload &&
          other.version == version &&
          other.owner == owner &&
          other.category == category &&
          other.logicalKey == logicalKey &&
          other.disposition == disposition &&
          other.fingerprint == fingerprint;

  @override
  int get hashCode => Object.hash(
    version,
    owner,
    category,
    logicalKey,
    disposition,
    fingerprint,
  );
}

enum NotificationPayloadParseStatus {
  valid,
  missingOrEmpty,
  oversized,
  containsControlCharacters,
  malformedJson,
  unsupportedVersion,
  foreignOwner,
  invalidSchema,
}

/// Non-throwing result of parsing an opaque OS notification payload.
final class NotificationPayloadParseResult {
  const NotificationPayloadParseResult.valid(NotificationPayload this.payload)
    : status = NotificationPayloadParseStatus.valid,
      rawVersion = NotificationPayload.currentVersion;

  const NotificationPayloadParseResult.failure(this.status, {this.rawVersion})
    : payload = null;

  final NotificationPayloadParseStatus status;
  final NotificationPayload? payload;
  final int? rawVersion;

  bool get isValid =>
      status == NotificationPayloadParseStatus.valid && payload != null;

  bool get isOwned => isValid;
}

/// Strict encoder and defensive parser for [NotificationPayload] (`Phase 6.2`).
final class NotificationPayloadCodec {
  const NotificationPayloadCodec();

  static const String _keyVersion = 'version';
  static const String _keyOwner = 'owner';
  static const String _keyKind = 'kind';
  static const String _keyLogicalKey = 'logical_key';
  static const String _keyDisposition = 'disposition';
  static const String _keyFingerprint = 'fingerprint';

  static const Set<String> _expectedKeys = <String>{
    _keyVersion,
    _keyOwner,
    _keyKind,
    _keyLogicalKey,
    _keyDisposition,
    _keyFingerprint,
  };

  String encode(NotificationPayload payload) {
    payload.validateOrThrow();
    final encoded = jsonEncode(<String, Object?>{
      _keyVersion: payload.version,
      _keyOwner: payload.owner,
      _keyKind: payload.category.storageKey,
      _keyLogicalKey: payload.logicalKey,
      _keyDisposition: payload.disposition.storageKey,
      _keyFingerprint: payload.fingerprint,
    });
    if (utf8.encode(encoded).length >
        NotificationPayload.maxEncodedLengthBytes) {
      throw const DomainValidationException(
        'Encoded NotificationPayload exceeds maxEncodedLengthBytes.',
      );
    }
    return encoded;
  }

  /// Parses [raw] defensively without throwing on untrusted or malformed data.
  NotificationPayloadParseResult tryDecode(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return const NotificationPayloadParseResult.failure(
        NotificationPayloadParseStatus.missingOrEmpty,
      );
    }
    if (NotificationDigest.containsControlCharacters(raw)) {
      return const NotificationPayloadParseResult.failure(
        NotificationPayloadParseStatus.containsControlCharacters,
      );
    }
    if (utf8.encode(raw).length > NotificationPayload.maxEncodedLengthBytes) {
      return const NotificationPayloadParseResult.failure(
        NotificationPayloadParseStatus.oversized,
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      return const NotificationPayloadParseResult.failure(
        NotificationPayloadParseStatus.malformedJson,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      return const NotificationPayloadParseResult.failure(
        NotificationPayloadParseStatus.malformedJson,
      );
    }

    if (decoded.length != _expectedKeys.length ||
        !decoded.keys.every(_expectedKeys.contains)) {
      return const NotificationPayloadParseResult.failure(
        NotificationPayloadParseStatus.invalidSchema,
      );
    }

    final rawVersion = decoded[_keyVersion];
    if (rawVersion is! int) {
      return const NotificationPayloadParseResult.failure(
        NotificationPayloadParseStatus.invalidSchema,
      );
    }
    if (rawVersion != NotificationPayload.currentVersion) {
      return NotificationPayloadParseResult.failure(
        NotificationPayloadParseStatus.unsupportedVersion,
        rawVersion: rawVersion,
      );
    }

    final rawOwner = decoded[_keyOwner];
    if (rawOwner is! String || rawOwner.isEmpty) {
      return const NotificationPayloadParseResult.failure(
        NotificationPayloadParseStatus.invalidSchema,
        rawVersion: NotificationPayload.currentVersion,
      );
    }
    if (rawOwner != NotificationPayload.expectedOwner) {
      return const NotificationPayloadParseResult.failure(
        NotificationPayloadParseStatus.foreignOwner,
        rawVersion: NotificationPayload.currentVersion,
      );
    }

    final rawKind = decoded[_keyKind];
    final rawLogicalKey = decoded[_keyLogicalKey];
    final rawDisposition = decoded[_keyDisposition];
    final rawFingerprint = decoded[_keyFingerprint];
    if (rawKind is! String ||
        rawLogicalKey is! String ||
        rawDisposition is! String ||
        rawFingerprint is! String) {
      return const NotificationPayloadParseResult.failure(
        NotificationPayloadParseStatus.invalidSchema,
        rawVersion: NotificationPayload.currentVersion,
      );
    }

    final category = NotificationCategory.tryParseStorageKey(rawKind);
    final disposition = NotificationDeliveryDisposition.tryParseStorageKey(
      rawDisposition,
    );
    if (category == null ||
        disposition == null ||
        !NotificationIdGenerator.isValidLogicalKey(rawLogicalKey) ||
        !NotificationFingerprint.isValid(rawFingerprint)) {
      return const NotificationPayloadParseResult.failure(
        NotificationPayloadParseStatus.invalidSchema,
        rawVersion: NotificationPayload.currentVersion,
      );
    }

    return NotificationPayloadParseResult.valid(
      NotificationPayload(
        version: rawVersion,
        owner: rawOwner,
        category: category,
        logicalKey: rawLogicalKey,
        disposition: disposition,
        fingerprint: rawFingerprint,
      ),
    );
  }
}
