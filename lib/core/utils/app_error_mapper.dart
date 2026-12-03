import '../../features/resolutions/domain/exceptions/domain_exceptions.dart';

/// Centralized, privacy-safe error message mapping (`Standards` §E, §G, §H).
/// Never exposes raw database exceptions, SQL statements, or personal data.
abstract final class AppErrorMapper {
  static String toUserMessage(
    Object error, {
    String fallback = 'Something went wrong. Please try again.',
  }) {
    if (error is ResolutionDomainException) {
      return error.message;
    }
    return fallback;
  }
}
