enum RepositoryErrorCode {
  validation,
  unauthenticated,
  forbidden,
  notFound,
  conflict,
  network,
  unavailable,
  unexpected,
}

final class RepositoryException implements Exception {
  const RepositoryException(this.code, this.message);

  final RepositoryErrorCode code;
  final String message;

  @override
  String toString() => message;
}
