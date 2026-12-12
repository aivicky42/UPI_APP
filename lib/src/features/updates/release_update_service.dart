/// Boundary for an update implementation added after a public release endpoint
/// is configured. It intentionally performs no network request in Phase 0.
class ReleaseUpdateService {
  UpdateCheckResult check() => const UpdateCheckResult(
        message:
            'Update checks are not configured. Set a public GitHub Releases source during release setup.',
      );
}

class UpdateCheckResult {
  const UpdateCheckResult({required this.message});
  final String message;
}
