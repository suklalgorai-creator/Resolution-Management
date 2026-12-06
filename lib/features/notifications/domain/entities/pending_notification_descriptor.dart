import '../services/notification_payload_codec.dart';
import 'notification_category.dart';

/// Ownership classification of an observed OS/plugin pending request.
enum PendingNotificationOwnership {
  owned,
  foreignOwner,
  unsupportedVersion,
  malformedOrUnrelated,
}

/// Domain-independent descriptor of a pending notification returned by the
/// platform plugin (`Phase 6.2`).
///
/// Reflects only what `flutter_local_notifications` actually exposes (`id` and
/// `payload`, plus validated metadata decoded from our own opaque payload).
/// Never fabricates scheduled timestamps, timezones, channels, or source records.
final class PendingNotificationDescriptor {
  const PendingNotificationDescriptor({
    required this.notificationId,
    required this.rawPayload,
    required this.ownership,
    required this.payloadValidationStatus,
    this.validatedPayload,
  });

  /// Maps raw plugin `(notificationId, payload)` defensively without throwing.
  factory PendingNotificationDescriptor.fromRaw({
    required int notificationId,
    String? payload,
    NotificationPayloadCodec codec = const NotificationPayloadCodec(),
  }) {
    final parseResult = codec.tryDecode(payload);
    final ownership = switch (parseResult.status) {
      NotificationPayloadParseStatus.valid =>
        PendingNotificationOwnership.owned,
      NotificationPayloadParseStatus.foreignOwner =>
        PendingNotificationOwnership.foreignOwner,
      NotificationPayloadParseStatus.unsupportedVersion =>
        PendingNotificationOwnership.unsupportedVersion,
      NotificationPayloadParseStatus.missingOrEmpty ||
      NotificationPayloadParseStatus.oversized ||
      NotificationPayloadParseStatus.containsControlCharacters ||
      NotificationPayloadParseStatus.malformedJson ||
      NotificationPayloadParseStatus.invalidSchema =>
        PendingNotificationOwnership.malformedOrUnrelated,
    };

    return PendingNotificationDescriptor(
      notificationId: notificationId,
      rawPayload: payload,
      ownership: ownership,
      payloadValidationStatus: parseResult.status,
      validatedPayload: parseResult.payload,
    );
  }

  final int notificationId;
  final String? rawPayload;
  final PendingNotificationOwnership ownership;
  final NotificationPayloadParseStatus payloadValidationStatus;
  final NotificationPayload? validatedPayload;

  bool get isOwned =>
      ownership == PendingNotificationOwnership.owned &&
      validatedPayload != null;

  String? get logicalKey => validatedPayload?.logicalKey;
  String? get fingerprint => validatedPayload?.fingerprint;
  NotificationCategory? get category => validatedPayload?.category;
  NotificationDeliveryDisposition? get disposition =>
      validatedPayload?.disposition;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PendingNotificationDescriptor &&
          other.notificationId == notificationId &&
          other.rawPayload == rawPayload &&
          other.ownership == ownership &&
          other.payloadValidationStatus == payloadValidationStatus &&
          other.validatedPayload == validatedPayload;

  @override
  int get hashCode => Object.hash(
    notificationId,
    rawPayload,
    ownership,
    payloadValidationStatus,
    validatedPayload,
  );
}
