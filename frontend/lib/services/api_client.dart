import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';

/// Error yang sudah berisi pesan siap tampil ke pengguna.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  static const String _tokenKey = 'flore_token';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String? _token;
  String? get token => _token;

  /// Dipanggil saat server menjawab 401 padahal ada token (token kedaluwarsa).
  void Function()? onUnauthorized;

  late final Dio dio = _createDio();

  Dio _createDio() {
    final d = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: <String, dynamic>{'Accept': 'application/json'},
      ),
    );
    d.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final t = _token;
          if (t != null) options.headers['Authorization'] = 'Bearer $t';
          handler.next(options);
        },
        onError: (e, handler) {
          if (e.response?.statusCode == 401 && _token != null) {
            onUnauthorized?.call();
          }
          handler.next(e);
        },
      ),
    );
    return d;
  }

  Future<void> loadToken() async {
    try {
      _token = await _storage.read(key: _tokenKey);
    } catch (_) {
      _token = null;
    }
  }

  Future<void> saveToken(String token) async {
    _token = token;
    try {
      await _storage.write(key: _tokenKey, value: token);
    } catch (_) {
      // Penyimpanan gagal: sesi tetap jalan selama aplikasi terbuka.
    }
  }

  Future<void> clearToken() async {
    _token = null;
    try {
      await _storage.delete(key: _tokenKey);
    } catch (_) {}
  }

  /// Menjalankan request dan mengubah semua error jaringan/server
  /// menjadi [ApiException] berpesan Bahasa Indonesia.
  Future<T> guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  ApiException _toApiException(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) {
      return ApiException(data['message'] as String, e.response?.statusCode);
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException('Koneksi ke server timeout. Coba lagi.');
      case DioExceptionType.connectionError:
        return const ApiException(
            'Tidak dapat terhubung ke server. Pastikan backend berjalan dan alamat API benar.');
      default:
        final code = e.response?.statusCode;
        return ApiException(
            code == null ? 'Terjadi kesalahan jaringan.' : 'Terjadi kesalahan server ($code).',
            code);
    }
  }
}

/// Ambil `data` dari respons standar { success, message, data }.
dynamic unwrap(Response<dynamic> res) {
  final body = res.data;
  if (body is Map) return body['data'];
  return null;
}

Map<String, dynamic> unwrapMap(Response<dynamic> res) =>
    Map<String, dynamic>.from(unwrap(res) as Map);

List<Map<String, dynamic>> unwrapList(Response<dynamic> res) {
  final d = unwrap(res);
  if (d is! List) return <Map<String, dynamic>>[];
  return d.map((e) => Map<String, dynamic>.from(e as Map)).toList();
}
