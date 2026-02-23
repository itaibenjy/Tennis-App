/// Base class for all application failures
abstract class Failure {
  final String message;
  const Failure(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

/// Network / HTTP related failure
class NetworkFailure extends Failure {
  final int? statusCode;
  const NetworkFailure(super.message, {this.statusCode});
}

/// Authentication failure (not signed in, token expired)
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Data not found
class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

/// Parsing / serialisation failure
class ParseFailure extends Failure {
  const ParseFailure(super.message);
}

/// Generic unexpected failure
class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}
