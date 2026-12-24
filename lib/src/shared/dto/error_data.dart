/// [ErrorData] can be used to get the details of the exception caused
/// [message] [moreInfo] [code] [status] are used to know more details
class ErrorData {
  final String? message, moreInfo;
  final int? code, status;

  ErrorData(this.code, this.message, this.moreInfo, this.status);

  factory ErrorData.fromJson(Map<String, dynamic> json) {
    String? message = json['message'] as String?;
    if (message == null && json['errors'] is List) {
      final errors = json['errors'] as List;
      if (errors.isNotEmpty && errors.first is Map) {
        message = (errors.first as Map)['message']?.toString();
      }
    }
    return ErrorData(
      _toInt(json['code']),
      message,
      (json['more_info'] ?? json['moreInfo'])?.toString(),
      _toInt(json['status']),
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  factory ErrorData.getGenericErrorData() {
    return ErrorData(00, 'Unknown Error Occurred', 'Unknown Error', 500);
  }

  factory ErrorData.generateFromException(Exception e) {
    return ErrorData(00, e.toString(), e.runtimeType.toString(), 500);
  }

  @override
  String toString() {
    return '{message: $message, moreInfo: $moreInfo, code: $code, status: $status}';
  }
}
