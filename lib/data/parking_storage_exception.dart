class ParkingStorageException implements Exception {
  const ParkingStorageException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => cause == null ? message : '$message ($cause)';
}
