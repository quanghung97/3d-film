import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/api_response.dart';

/// Requires a successful API envelope carrying a non-null typed payload.
extension ApiResponseDataX<T> on ApiResponse<T> {
  T requireData() {
    if (!success) {
      throw ApiException.fromResponse(this);
    }
    if (data == null) {
      throw ApiException.customError(
        errorMessage: 'The server response is missing its data payload.',
      );
    }
    return data!;
  }
}
