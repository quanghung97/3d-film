/// Named Dio scopes for injectable. This base project is mono-backend, so
/// there is a single [main] scope; the name still exists so API factories
/// declare an explicit `@Named(DioScope.main)` dependency rather than an
/// ambient unnamed `Dio`.
abstract final class DioScope {
  static const main = 'dio.main';
  static const nominatim = 'dio.nominatim';
}
