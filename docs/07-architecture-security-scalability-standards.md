# Resolution Assistant — Architecture, Security & Scalability Standards

These standards are mandatory for every development phase of **Resolution Assistant** (beginning immediately and retroactively enforced on Phase 1–4 modules).

---

## A. Modularity
- Target **200–300 lines** per source file.
- Treat **400 lines** as a warning threshold.
- Avoid files above **500 lines** without documented justification.
- **Never** create **900+ line** monolithic files.
- Separate UI, providers, use cases, domain models, repositories, and data sources.
- Avoid unnecessary fragmentation and circular dependencies.

## B. Architecture
- Follow feature-first architecture.
- Keep domain logic independent of Flutter UI and database implementations.
- UI must not directly access database tables.
- Use repository interfaces and dependency injection.
- Keep business rules inside domain/use-case layers.
- Define clear contracts between independent features.
- Avoid duplicate business logic.
- Do not introduce microservices or unnecessary abstractions for the MVP.

## C. Scalability and Performance
- Use efficient indexed database queries.
- Implement pagination for potentially large datasets.
- Avoid unnecessary Riverpod rebuilds.
- Avoid loading entire activity histories unnecessarily.
- Use transactions for multi-step data modifications.
- Monitor memory, startup time, and rendering performance.
- Keep background operations isolated from UI.

## D. Data Integrity
- Validate input at appropriate application boundaries.
- Enforce database constraints.
- Prevent duplicate operations through idempotency where applicable.
- Preserve historical activity records.
- Use explicit database migrations.
- Test migration and backup/restore scenarios.
- Never silently discard user data after migration or sync errors.

## E. Security
- Never hardcode private API keys, passwords, service credentials, or secrets in the Flutter application.
- Use secure storage for sensitive local credentials.
- Evaluate encryption for sensitive local data (e.g., SQLCipher + Android Keystore).
- Use HTTPS/TLS for network communication.
- Configure Android exported components, `allowBackup`, and permissions carefully.
- Validate deep links and external input.
- Avoid sensitive information in logs, crash reports, and analytics.
- Audit dependencies (`flutter pub outdated` / advisory checks) for known vulnerabilities.
- Do not trust client-side validation for security-sensitive operations.

## F. Anti-Tampering
- Prepare release builds with Dart obfuscation (`--obfuscate`) and separated debug symbols (`--split-debug-info`).
- Preserve mapping/debug information securely for crash investigation.
- Treat root detection as a risk signal, not a security guarantee.
- Evaluate Play Integrity API when Google Play distribution and backend verification are introduced.
- Never trust client-reported XP, subscriptions, ownership, or integrity status as authoritative.
- Enforce sensitive authorization and validation on the backend when available.
- Clearly document the limitations of offline-only tamper protection.

## G. Privacy
- Follow data minimization.
- Avoid collecting unnecessary personal information.
- Design export and deletion workflows.
- Keep sensitive personal data out of logs and analytics.
- Make future cloud and AI data-sharing transparent.
- Preserve user ownership and control of personal data.

## H. Reliability
- Centralize error handling (`AppErrorMapper`).
- Use meaningful error states and retry mechanisms.
- Support offline operation gracefully.
- Handle notification permission failures.
- Protect against duplicate requests and partial database updates.
- Maintain diagnostic logging without exposing personal information.

## I. Testing and Automation
- Unit tests for domain logic.
- Widget tests for UI.
- Integration tests for complete user flows.
- Database migration tests.
- Repository and provider tests.
- Security-related validation tests.
- Run `dart format`, `flutter analyze`, and `flutter test` after every phase.
- Introduce CI checks for future pull requests.
- Review dependency vulnerabilities periodically.

## J. Required Final Report Format
Every phase report must include:
1. Files created and modified.
2. Major file line counts.
3. Modularity and dependency decisions.
4. Security implications.
5. Database/schema changes.
6. Performance considerations.
7. Tests executed and results.
8. Known limitations and deferred security work.
