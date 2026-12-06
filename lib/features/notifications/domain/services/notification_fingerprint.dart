import '../../../../core/utils/local_date.dart';
import '../../../../core/utils/timezone_service.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/notification_category.dart';
import 'notification_digest.dart';
import 'notification_id_generator.dart';

/// Canonical inputs hashed into a versioned schedule fingerprint.
final class NotificationFingerprintInput {
  NotificationFingerprintInput({
    required this.category,
    required this.sourceType,
    required this.sourceId,
    required this.logicalOccurrenceDate,
    required this.slotIndex,
    required this.intendedFireAtUtcMillis,
    required this.ianaTimezone,
    required this.scheduleSignature,
    required this.disposition,
  }) {
    validateOrThrow();
  }

  static const int maxScheduleSignatureLength = 128;
  static const int maxTimezoneLength = 128;

  final NotificationCategory category;
  final NotificationSourceType sourceType;
  final String sourceId;
  final LocalDate logicalOccurrenceDate;
  final int slotIndex;
  final int intendedFireAtUtcMillis;
  final String ianaTimezone;
  final String scheduleSignature;
  final NotificationDeliveryDisposition disposition;

  void validateOrThrow() {
    if (sourceType != category.expectedSourceType) {
      throw DomainValidationException(
        'Fingerprint sourceType ${sourceType.storageKey} does not match '
        'category ${category.storageKey}.',
      );
    }
    if (sourceId.trim().isEmpty ||
        sourceId.trim() != sourceId ||
        sourceId.length > NotificationLogicalIdentity.maxSourceIdLength ||
        NotificationDigest.containsControlCharacters(sourceId)) {
      throw const DomainValidationException('Fingerprint sourceId is invalid.');
    }
    if (slotIndex < 0) {
      throw const DomainValidationException(
        'Fingerprint slotIndex must be non-negative.',
      );
    }
    if (intendedFireAtUtcMillis <= 0) {
      throw const DomainValidationException(
        'Fingerprint intendedFireAtUtcMillis must be positive.',
      );
    }
    if (!FlutterTimezoneService.isPlausibleIanaIdentifier(ianaTimezone) ||
        ianaTimezone.trim() != ianaTimezone ||
        ianaTimezone.length > maxTimezoneLength ||
        NotificationDigest.containsControlCharacters(ianaTimezone)) {
      throw const DomainValidationException(
        'Fingerprint ianaTimezone must be a valid non-empty IANA identifier.',
      );
    }
    if (scheduleSignature.trim().isEmpty ||
        scheduleSignature.trim() != scheduleSignature ||
        scheduleSignature.length > maxScheduleSignatureLength ||
        NotificationDigest.containsControlCharacters(scheduleSignature)) {
      throw const DomainValidationException(
        'Fingerprint scheduleSignature must be a trimmed non-empty token up '
        'to 128 characters without control characters.',
      );
    }
  }
}

/// Generates and validates versioned, privacy-safe schedule fingerprints.
final class NotificationFingerprint {
  const NotificationFingerprint();

  static const String fingerprintVersion = 'fp_v1';
  static const String prefix = 'fp1:';

  static final RegExp _pattern = RegExp(r'^fp1:[0-9a-f]{32}$');

  static bool isValid(String? value) =>
      value != null && _pattern.hasMatch(value);

  String generate(NotificationFingerprintInput input) {
    input.validateOrThrow();
    final canonicalBytes = NotificationDigest.encodeCanonicalTuple(<String>[
      fingerprintVersion,
      input.category.storageKey,
      input.sourceType.storageKey,
      input.sourceId,
      input.logicalOccurrenceDate.toIsoString(),
      input.slotIndex.toString(),
      input.intendedFireAtUtcMillis.toString(),
      input.ianaTimezone,
      input.scheduleSignature,
      input.disposition.storageKey,
    ]);
    final hex = NotificationDigest.sha256Hex(canonicalBytes).substring(0, 32);
    return '$prefix$hex';
  }
}
