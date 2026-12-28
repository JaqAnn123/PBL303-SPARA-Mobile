import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Error dari API Laravel (validasi, 401, server error, dsb.).
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.errors});

  final String message;
  final int? statusCode;
  final Map<String, List<String>>? errors;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Client HTTP tipis untuk backend SPARA (Laravel + JWT).
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  /// Bisa dioverride saat run/build:
  /// `flutter run --dart-define=SPARA_API_BASE_URL=http://192.168.1.10:8000/api/`
  static const String _envBaseUrl = String.fromEnvironment(
    'SPARA_API_BASE_URL',
  );

  static String? _resolvedBaseUrl;

  static String _normalizeBase(String raw) =>
      raw.endsWith('/') ? raw : '$raw/';

  static String get _defaultBaseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _normalizeBase(_envBaseUrl);
    }
    return 'http://127.0.0.1:8000/api/';
  }

  static List<String> get _candidateBaseUrls {
    if (_envBaseUrl.isNotEmpty) {
      return [_normalizeBase(_envBaseUrl)];
    }
    if (_resolvedBaseUrl != null) {
      return [_resolvedBaseUrl!];
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      // HP fisik via USB (adb reverse tcp:8000 tcp:8000) memakai 127.0.0.1,
      // sedangkan Android Emulator memakai 10.0.2.2 untuk mengakses host PC.
      return const [
        'http://127.0.0.1:8000/api/',
        'http://10.0.2.2:8000/api/',
      ];
    }
    return [_defaultBaseUrl];
  }

  static String get baseUrl => _resolvedBaseUrl ?? _defaultBaseUrl;

  http.Client _http = http.Client();

  /// Ganti client HTTP (dipakai widget/unit test untuk memalsukan response).
  @visibleForTesting
  set httpClient(http.Client client) => _http = client;

  /// Kembalikan client ke kondisi awal (khusus test).
  @visibleForTesting
  void resetForTesting() {
    _token = null;
    _resolvedBaseUrl = null;
    onUnauthorized = null;
    onTokenRefreshed = null;
    _refreshFuture = null;
    _http = http.Client();
  }

  String? _token;
  Future<bool>? _refreshFuture;

  /// Dipanggil saat permintaan terautentikasi menerima HTTP 401 (token kedaluwarsa/tidak valid).
  VoidCallback? onUnauthorized;
  Future<void> Function(String token)? onTokenRefreshed;

  String? get token => _token;

  void setToken(String? token) => _token = token;

  Map<String, String> get _authHeaders {
    final headers = <String, String>{'Accept': 'application/json'};
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Map<String, String> get _headers => {
    ..._authHeaders,
    'Content-Type': 'application/json',
  };

  Future<dynamic> get(String path) async {
    return _send(path, (uri) => _http.get(uri, headers: _headers));
  }

  Future<dynamic> post(String path, [Map<String, dynamic>? body]) async {
    return _send(
      path,
      (uri) => _http.post(
        uri,
        headers: _headers,
        body: jsonEncode(body ?? const <String, dynamic>{}),
      ),
    );
  }

  /// Kirim satu file sebagai `multipart/form-data`.
  Future<dynamic> postMultipart(
    String path, {
    required String field,
    required List<int> bytes,
    required String filename,
    String? contentType,
  }) async {
    return _send(path, (uri) async {
      final request = http.MultipartRequest('POST', uri)
        ..headers.addAll(_authHeaders)
        ..files.add(
          http.MultipartFile.fromBytes(
            field,
            bytes,
            filename: filename,
            contentType: contentType == null
                ? null
                : http.MediaType.parse(contentType),
          ),
        );
      final streamed = await _http.send(request);
      return http.Response.fromStream(streamed);
    });
  }

  /// URL absolut untuk file media (`/storage/...`) yang disajikan backend.
  ///
  /// Host disamakan dengan [baseUrl] supaya foto tetap terbuka di emulator
  /// Android (10.0.2.2) maupun HP fisik via `adb reverse` (127.0.0.1).
  String? mediaUrl(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return null;
    final uri = Uri.tryParse(value);
    if (uri == null) return value;
    final base = Uri.parse(baseUrl);
    if (!uri.hasScheme) {
      return base.resolve(value).toString();
    }
    if (!uri.path.contains('/storage/')) return value;
    return uri
        .replace(
          scheme: base.scheme,
          host: base.host,
          port: base.hasPort ? base.port : null,
        )
        .toString();
  }

  Uri _uriForBase(String base, String path) {
    final clean = path.startsWith('/') ? path.substring(1) : path;
    return Uri.parse('$base$clean');
  }

  Future<dynamic> _send(
    String path,
    Future<http.Response> Function(Uri uri) request,
  ) async {
    final requestToken = _token;
    var response = await _requestWithFallback(path, request);
    final normalizedPath = path.startsWith('/') ? path.substring(1) : path;
    final canRefresh = normalizedPath != 'login' && normalizedPath != 'register';

    if (response.statusCode == 401 &&
        canRefresh &&
        requestToken != null &&
        requestToken.isNotEmpty) {
      if (await _refreshToken(requestToken)) {
        response = await _requestWithFallback(path, request);
      }
    }

    return _decodeResponse(
      response,
      notifyUnauthorized: canRefresh &&
          requestToken != null &&
          requestToken.isNotEmpty,
    );
  }

  Future<http.Response> _requestWithFallback(
    String path,
    Future<http.Response> Function(Uri uri) request,
  ) async {
    final candidates = _candidateBaseUrls;
    http.Response? response;
    Object? lastError;

    for (var i = 0; i < candidates.length; i++) {
      final base = candidates[i];
      final isFallbackProbe = candidates.length > 1 && i == candidates.length - 1;
      final timeout = isFallbackProbe
          ? const Duration(seconds: 5)
          : const Duration(seconds: 20);
      try {
        response = await request(_uriForBase(base, path)).timeout(timeout);
        if (_envBaseUrl.isEmpty) {
          _resolvedBaseUrl = base;
        }
        break;
      } catch (e) {
        lastError = e;
      }
    }

    if (response == null) {
      final androidHint =
          (!kIsWeb &&
              defaultTargetPlatform == TargetPlatform.android &&
              _envBaseUrl.isEmpty)
          ?           ' Jika memakai HP via kabel USB, pastikan "adb reverse tcp:8000 tcp:8000" '
          'sudah dijalankan dan server Laravel aktif di port 8000.'
          : '';
      if (lastError is TimeoutException) {
        throw ApiException(
          'Waktu tunggu koneksi ke server habis.$androidHint',
        );
      }
      throw ApiException(
        'Tidak dapat terhubung ke server ($baseUrl). Pastikan server backend '
        'aktif.$androidHint',
      );
    }

    return response;
  }

  Future<bool> _refreshToken(String failedToken) async {
    if (_token != failedToken) {
      return _token != null && _token!.isNotEmpty;
    }

    final currentRefresh = _refreshFuture;
    if (currentRefresh != null) {
      final refreshed = await currentRefresh;
      return refreshed || (_token != null && _token != failedToken);
    }

    final refresh = _performTokenRefresh(failedToken);
    _refreshFuture = refresh;
    try {
      return await refresh;
    } finally {
      if (identical(_refreshFuture, refresh)) {
        _refreshFuture = null;
      }
    }
  }

  Future<bool> _performTokenRefresh(String failedToken) async {
    final response = await _requestWithFallback(
      '/refresh',
      (uri) => _http
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $failedToken',
            },
            body: jsonEncode(const <String, dynamic>{}),
          )
          .timeout(const Duration(seconds: 20)),
    );

    if (response.statusCode == 401) return false;

    final decoded = _decodeResponse(response);
    if (decoded is! Map ||
        decoded['access_token'] is! String ||
        (decoded['access_token'] as String).isEmpty) {
      throw ApiException('Respons refresh token dari server tidak dikenali.');
    }

    final refreshedToken = decoded['access_token'] as String;
    if (_token != failedToken) {
      return _token != null && _token!.isNotEmpty;
    }

    _token = refreshedToken;
    await onTokenRefreshed?.call(refreshedToken);
    return true;
  }

  dynamic _decodeResponse(
    http.Response response, {
    bool notifyUnauthorized = true,
  }) {
    dynamic decoded;
    final raw = response.body;
    if (raw.isNotEmpty) {
      try {
        decoded = jsonDecode(raw);
      } catch (_) {
        decoded = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    var message = _defaultErrorMessage(response.statusCode);
    Map<String, List<String>>? errors;

    if (decoded is Map) {
      if (decoded['message'] is String &&
          (decoded['message'] as String).trim().isNotEmpty) {
        message = (decoded['message'] as String).trim();
      }
      final rawErrors = decoded['errors'];
      if (rawErrors is Map) {
        errors = rawErrors.map(
          (key, value) => MapEntry(
            '$key',
            value is List ? value.map((e) => '$e').toList() : ['$value'],
          ),
        );
        if (errors.isNotEmpty && errors.values.first.isNotEmpty) {
          message = errors.values.first.first;
        }
      }
    }

    if (response.statusCode == 401 &&
        notifyUnauthorized &&
        _token != null &&
        _token!.isNotEmpty) {
      onUnauthorized?.call();
    }

    throw ApiException(
      _humanizeMessage(message, statusCode: response.statusCode),
      statusCode: response.statusCode,
      errors: errors,
    );
  }

  static String _defaultErrorMessage(int statusCode) {
    if (statusCode == 401) {
      return 'Sesi Anda tidak valid atau telah berakhir. Silakan masuk kembali.';
    }
    if (statusCode == 403) {
      return 'Anda tidak memiliki izin untuk mengakses fitur ini.';
    }
    if (statusCode == 404) {
      return 'Data atau layanan yang diminta tidak ditemukan di server.';
    }
    if (statusCode == 422) {
      return 'Data yang dikirim belum valid. Periksa kembali isian Anda.';
    }
    if (statusCode == 429) {
      return 'Terlalu banyak permintaan dalam waktu singkat. Coba lagi sebentar lagi.';
    }
    if (statusCode >= 500) {
      return 'Server sedang mengalami gangguan ($statusCode). Silakan coba beberapa saat lagi.';
    }
    return 'Permintaan gagal diproses oleh server ($statusCode).';
  }

  static String _humanizeMessage(String raw, {required int statusCode}) {
    final trimmed = raw.trim();
    final lower = trimmed.toLowerCase();

    if (lower == 'unauthenticated.' || lower == 'token has expired') {
      return 'Sesi Anda telah berakhir. Silakan masuk kembali.';
    }
    if (lower == 'validation failed') {
      return 'Data yang dikirim belum valid. Periksa kembali semua kolom wajib.';
    }
    if (lower.contains('id number') && lower.contains('already been taken')) {
      return 'Nomor Induk sudah terdaftar. Silakan masuk atau gunakan Nomor Induk lain.';
    }
    if (lower.contains('email') && lower.contains('already been taken')) {
      return 'Alamat email sudah digunakan oleh akun lain.';
    }
    if (lower.contains('valid email')) {
      return 'Format alamat email tidak valid (contoh: nama@polibatam.ac.id).';
    }
    if (lower.contains('password') && lower.contains('at least 8')) {
      return 'Kata sandi baru minimal harus terdiri dari 8 karakter.';
    }
    if (lower.contains('password') && lower.contains('confirmation')) {
      return 'Konfirmasi kata sandi tidak cocok dengan kata sandi baru.';
    }
    if (lower.startsWith('room already booked on ')) {
      final slot = trimmed.substring('room already booked on '.length);
      return 'Ruangan sudah dipesan pada jadwal $slot. Pilih tanggal atau jam lain.';
    }
    if (lower.startsWith('equipment already borrowed on ')) {
      final slot = trimmed.substring('equipment already borrowed on '.length);
      return 'Peralatan sedang dipinjam pada jadwal $slot. Pilih tanggal atau jam lain.';
    }
    if (lower == 'maximum loan period is 30 days.') {
      return 'Durasi peminjaman maksimal 30 hari sekaligus.';
    }
    if (lower == 'end_date cannot be before start_date.') {
      return 'Tanggal selesai tidak boleh lebih awal dari tanggal mulai.';
    }
    if (statusCode >= 500 && lower.startsWith('server error')) {
      return 'Server sedang mengalami gangguan ($statusCode). Silakan coba beberapa saat lagi.';
    }
    return trimmed;
  }
}
