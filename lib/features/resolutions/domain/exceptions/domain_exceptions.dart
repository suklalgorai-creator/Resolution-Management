/// Base exception for domain rule violations in Resolution Management.
sealed class ResolutionDomainException implements Exception {
  const ResolutionDomainException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when required fields or invariants (`BR-01`, `BR-02`, etc.) fail.
final class DomainValidationException extends ResolutionDomainException {
  const DomainValidationException(super.message);
}

/// Thrown when an illegal lifecycle state transition is attempted.
final class InvalidLifecycleTransitionException
    extends ResolutionDomainException {
  const InvalidLifecycleTransitionException(super.message);
}

/// Thrown when a requested resolution or child record does not exist.
final class ResolutionNotFoundException extends ResolutionDomainException {
  const ResolutionNotFoundException(super.message);
}
