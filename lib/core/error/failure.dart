/// What the data layer returns to the layers above instead of raw exceptions.
sealed class Failure implements Exception {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No connection']);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server error']);
}
