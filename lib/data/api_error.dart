class ApiError implements Exception {
  ApiError(this.message, this.status);
  final String message;

  /// 0 when there was no answer.
  final int status;
  bool get offline => status == 0 || status >= 502;
  @override
  String toString() => message;
}
