import 'dart:convert';

import '../../../../core/utils/local_date.dart';
import '../../../../core/utils/timezone_service.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../services/notification_digest.dart';
import '../services/notification_fingerprint.dart';
import '../services/notification_id_generator.dart';
import '../services/notification_payload_codec.dart';
import 'notification_category.dart';

/// Immutable, privacy-safe desired notification descriptor produced by the
/// pure notification planner for later OS reconciliation (`Phase 6.2`).
final class DesiredNotification {
  DesiredNotification({
    required this.notificationId,
    required this.logicalKey,
    required this.category,
    required this.sourceType,
    required this.sourceId,
    required this.logicalOccurrenceDate,
    this.slotIndex = 0,
    String? channelId,
    required this.intendedFireAtUtcMillis,
    required this.ianaTimezone,
    required this.scheduleSignature,
    required this.disposition,
    required this.fingerprint,
    required this.encodedPayload,
    String? title,
    String? body,
  }) : channelId = channelId ?? category.defaultChannelId,
       title = title ?? category.genericTitle,
       body = body ?? category.genericBody {
    validateOrThrow();
  }

  static const int maxDisplayLength = 120;

  final int notificationId;
  final String logicalKey;
  final NotificationCategory category;
  final NotificationSourceType sourceType;
  final String sourceId;
  final LocalDate logicalOccurrenceDate;
  final int slotIndex;
  final String channelId;
  final int intendedFireAtUtcMillis;
  final String ianaTimezone;
  final String scheduleSignature;
  final NotificationDeliveryDisposition disposition;
  final String fingerprint;
  final String encodedPayload;
  final String title;
  final String body;

  void validateOrThrow() {
    if (!NotificationIdGenerator.isValidPlatformId(notificationId)) {
      throw const DomainValidationException(
        'DesiredNotification notificationId must be in 1..2147483647.',
      );
    }
    if (!NotificationIdGenerator.isValidLogicalKey(logicalKey)) {
      throw const DomainValidationException(
        'DesiredNotification logicalKey is invalid.',
      );
    }
    if (sourceType != category.expectedSourceType) {
      throw DomainValidationException(
        'DesiredNotification sourceType ${sourceType.storageKey} does not '
        'match category ${category.storageKey}.',
      );
    }
    if (sourceId.trim().isEmpty ||
        sourceId.trim() != sourceId ||
        sourceId.length > NotificationLogicalIdentity.maxSourceIdLength ||
        NotificationDigest.containsControlCharacters(sourceId)) {
      throw const DomainValidationException(
        'DesiredNotification sourceId is invalid.',
      );
    }
    if (slotIndex < 0) {
      throw const DomainValidationException(
        'DesiredNotification slotIndex must be non-negative.',
      );
    }
    if (channelId != category.defaultChannelId) {
      throw DomainValidationException(
        'DesiredNotification channelId $channelId does not match category '
        'channel ${category.defaultChannelId}.',
      );
    }
    if (intendedFireAtUtcMillis <= 0) {
      throw const DomainValidationException(
        'DesiredNotification intendedFireAtUtcMillis must be positive.',
      );
    }
    if (!FlutterTimezoneService.isPlausibleIanaIdentifier(ianaTimezone) ||
        ianaTimezone.trim() != ianaTimezone ||
        ianaTimezone.length > NotificationFingerprintInput.maxTimezoneLength ||
        NotificationDigest.containsControlCharacters(ianaTimezone)) {
      throw const DomainValidationException(
        'DesiredNotification ianaTimezone is invalid.',
      );
    }
    if (scheduleSignature.trim().isEmpty ||
        scheduleSignature.trim() != scheduleSignature ||
        scheduleSignature.length >
            NotificationFingerprintInput.maxScheduleSignatureLength ||
        NotificationDigest.containsControlCharacters(scheduleSignature)) {
      throw const DomainValidationException(
        'DesiredNotification scheduleSignature is invalid.',
      );
    }
    if (!NotificationFingerprint.isValid(fingerprint)) {
      throw const DomainValidationException(
        'DesiredNotification fingerprint is invalid.',
      );
    }
    if (utf8.encode(encodedPayload).length >
        NotificationPayload.maxEncodedLengthBytes) {
      throw const DomainValidationException(
        'DesiredNotification encodedPayload exceeds maxEncodedLengthBytes.',
      );
    }
    final decoded = const NotificationPayloadCodec().tryDecode(encodedPayload);
    if (!decoded.isValid ||
        decoded.payload!.category != category ||
        decoded.payload!.logicalKey != logicalKey ||
        decoded.payload!.disposition != disposition ||
        decoded.payload!.fingerprint != fingerprint) {
      throw const DomainValidationException(
        'DesiredNotification encodedPayload does not match descriptor metadata.',
      );
    }
    if (title != category.genericTitle ||
        body != category.genericBody ||
        title.length > maxDisplayLength ||
        body.length > maxDisplayLength ||
        NotificationDigest.containsControlCharacters(title) ||
        NotificationDigest.containsControlCharacters(body)) {
      throw const DomainValidationException(
        'DesiredNotification title and body must remain generic sanitized copy.',
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DesiredNotification &&
          other.notificationId == notificationId &&
          other.logicalKey == logicalKey &&
          other.category == category &&
          other.sourceType == sourceType &&
          other.sourceId == sourceId &&
          other.logicalOccurrenceDate == logicalOccurrenceDate &&
          other.slotIndex == slotIndex &&
          other.channelId == channelId &&
          other.intendedFireAtUtcMillis == intendedFireAtUtcMillis &&
          other.ianaTimezone == ianaTimezone &&
          other.scheduleSignature == scheduleSignature &&
          other.disposition == disposition &&
          other.fingerprint == fingerprint &&
          other.encodedPayload == encodedPayload &&
          other.title == title &&
          other.body == body;

  @override
  int get hashCode => Object.hash(
    notificationId,
    logicalKey,
    category,
    sourceType,
    sourceId,
    logicalOccurrenceDate,
    slotIndex,
    channelId,
    intendedFireAtUtcMillis,
    ianaTimezone,
    scheduleSignature,
    disposition,
    fingerprint,
    encodedPayload,
    title,
    body,
  );
}
