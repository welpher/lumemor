import 'package:dio/dio.dart';

import '../core/trust.dart';

/// Builds the one Dio every lumemor call rides: the contract's generated
/// client sits on top of it, and the HTTPS TOFU pinning (security §2) and the
/// 401 hand-back live here rather than in each caller.
///
/// [baseUrl] is the instance's REST root (`<origin>/api/v1`) -- the generated
/// operations carry contract-relative paths, exactly as before.
Dio buildLumemorDio({
  required String baseUrl,
  CertificateTrust? trust,
  void Function()? onUnauthorized,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  if (trust != null) {
    dio.httpClientAdapter = trust.adapter();
  }
  if (onUnauthorized != null) {
    // An authenticated call refused with 401 means the credential is dead.
    // The login and pairing calls carry no Authorization header, so a wrong
    // password stays an inline error instead of signing the app out.
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          final carried = error.requestOptions.headers['Authorization'];
          if (error.response?.statusCode == 401 && carried != null) {
            onUnauthorized();
          }
          handler.next(error);
        },
      ),
    );
  }
  return dio;
}
