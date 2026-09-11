/// HTTP status codes used across the application.
abstract final class AppStatusCodeConstants {
  // ---------------------------------------------------------------------------
  // Success
  // ---------------------------------------------------------------------------

  /// The request succeeded.
  static const int ok = 200;

  /// The request succeeded and a new resource was created.
  static const int created = 201;

  /// The request succeeded and has no response body.
  static const int noContent = 204;

  // ---------------------------------------------------------------------------
  // Client errors
  // ---------------------------------------------------------------------------

  /// The request is malformed or contains invalid input.
  static const int badRequest = 400;

  /// Authentication is missing, invalid, expired, or revoked.
  static const int unauthorized = 401;

  /// Authentication succeeded but the user does not have permission.
  static const int forbidden = 403;

  /// The requested resource could not be found.
  static const int notFound = 404;

  /// The request conflicts with the current state of the resource.
  static const int conflict = 409;

  /// The request is syntactically valid but contains invalid domain data.
  static const int unprocessableEntity = 422;

  /// Too many requests were sent in a given amount of time.
  static const int tooManyRequests = 429;

  /// Payment is required to access the requested resource.
  static const int paymentRequired = 402;

  /// The requested resource is temporarily locked.
  static const int locked = 423;

  // ---------------------------------------------------------------------------
  // Server errors
  // ---------------------------------------------------------------------------

  /// The server encountered an unexpected error.
  static const int internalServerError = 500;

  /// The upstream server returned an invalid response.
  static const int badGateway = 502;

  /// The service is temporarily unavailable.
  static const int serviceUnavailable = 503;

  /// The upstream server did not respond in time.
  static const int gatewayTimeout = 504;

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Returns whether [statusCode] represents a successful HTTP response.
  static bool isSuccess(int? statusCode) =>
      statusCode != null && statusCode >= 200 && statusCode < 300;

  /// Returns whether [statusCode] represents a client error.
  static bool isClientError(int? statusCode) =>
      statusCode != null && statusCode >= 400 && statusCode < 500;

  /// Returns whether [statusCode] represents a server error.
  static bool isServerError(int? statusCode) =>
      statusCode != null && statusCode >= 500 && statusCode < 600;

  /// Returns whether authentication is required or no longer valid.
  static bool isUnauthorized(int? statusCode) => statusCode == unauthorized;
}
