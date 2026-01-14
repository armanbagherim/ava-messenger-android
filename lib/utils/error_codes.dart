/// Utility class for handling error codes and messages from API responses
abstract class ErrorCodes {
  /// Extract error message from response body
  static String messageFromBody(Map<String, dynamic> body) {
    // Try common error message fields
    if (body['error'] != null) {
      return body['error'] as String;
    }
    if (body['message'] != null) {
      return body['message'] as String;
    }
    if (body['error_description'] != null) {
      return body['error_description'] as String;
    }
    // Fallback to generic message
    return 'خطای نامعلوم';
  }
}
