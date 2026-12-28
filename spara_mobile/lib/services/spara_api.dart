import 'api_client.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/facility_model.dart';
import '../models/loan_model.dart';

class SparaApi {
  SparaApi._();

  static final SparaApi instance = SparaApi._();

  ApiClient get _client => ApiClient.instance;

  dynamic _unwrap(dynamic response) {
    if (response is Map && response.containsKey('data')) {
      return response['data'];
    }
    return response;
  }

  List<dynamic> _asList(dynamic value) {
    final data = _unwrap(value);
    if (data is List) return data;
    return const [];
  }

  Future<({String token, AppUser user})> login({
    required String idNumber,
    required String password,
  }) async {
    final dynamic response;
    try {
      response = await _client.post('/login', {
        'id_number': idNumber,
        'password': password,
      });
    } on ApiException catch (e) {
      if (e.errors != null && e.errors!.isNotEmpty) {
        rethrow;
      }
      final lower = e.message.trim().toLowerCase();
      if (e.statusCode == 401 &&
          (lower.startsWith('pengguna tidak ditemukan') ||
              lower.startsWith('kata sandi salah'))) {
        rethrow;
      }
      if (e.statusCode == 401 ||
          lower == 'login gagal' ||
          lower == 'unauthorized' ||
          lower == 'kredensial tidak valid.') {
        throw ApiException(
          'Nomor Induk atau kata sandi salah. Pastikan Nomor Induk terdaftar '
          'dan kata sandi yang Anda masukkan sudah benar.',
          statusCode: e.statusCode,
          errors: e.errors,
        );
      }
      if (e.statusCode == 403) {
        throw ApiException(
          'Akun Anda belum aktif atau tidak memiliki akses masuk. '
          'Hubungi Admin SBUM jika kendala berlanjut.',
          statusCode: e.statusCode,
          errors: e.errors,
        );
      }
      if (e.statusCode == 422 &&
          (lower == 'login gagal' || lower.contains('validation'))) {
        throw ApiException(
          'Format Nomor Induk atau kata sandi belum valid. Periksa kembali isian Anda.',
          statusCode: e.statusCode,
          errors: e.errors,
        );
      }
      rethrow;
    }
    if (response is! Map) {
      throw ApiException(
        'Respons login dari server tidak dikenali. Pastikan versi server sesuai.',
      );
    }
    final token = '${response['access_token'] ?? ''}';
    final rawUser = response['user'];
    if (token.isEmpty || rawUser is! Map) {
      final serverMessage = '${response['message'] ?? ''}'.trim();
      final detail =
          serverMessage.isEmpty || serverMessage.toLowerCase() == 'login gagal'
          ? 'Nomor Induk atau kata sandi tidak sesuai, atau data pengguna belum lengkap.'
          : serverMessage;
      throw ApiException(detail);
    }
    return (
      token: token,
      user: AppUser.fromJson(Map<String, dynamic>.from(rawUser)),
    );
  }

  Future<void> register({
    required String idNumber,
    required String name,
    required String email,
    required String phoneNumber,
    required int studyProgramId,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _client.post('/register', {
      'id_number': idNumber,
      'name': name,
      'email': email,
      'phone_number': phoneNumber,
      'study_program_id': studyProgramId,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
  }

  Future<AppUser> me() async {
    final response = await _client.get('/me');
    final data = _unwrap(response);
    if (data is Map) {
      final rawUser = data['user'];
      if (rawUser is Map) {
        return AppUser.fromJson(Map<String, dynamic>.from(rawUser));
      }
    }
    throw ApiException('Tidak dapat memuat data profil.');
  }

  Future<void> logout() async {
    try {
      await _client.post('/logout');
    } on ApiException {
      //
    }
  }

  Future<AppUser> uploadProfilePhoto({
    required List<int> bytes,
    required String filename,
  }) async {
    final lower = filename.toLowerCase();
    if (!lower.endsWith('.jpg') &&
        !lower.endsWith('.jpeg') &&
        !lower.endsWith('.png')) {
      throw ApiException('Format foto profil harus JPG, JPEG, atau PNG.');
    }
    final contentType = lower.endsWith('.png') ? 'image/png' : 'image/jpeg';
    final response = await _client.postMultipart(
      '/update-profile-photo',
      field: 'profile_picture',
      bytes: bytes,
      filename: filename,
      contentType: contentType,
    );
    return _userFromResponse(response);
  }

  Future<AppUser> _userFromResponse(dynamic response) async {
    final data = _unwrap(response);
    if (data is Map) {
      final rawUser = data['user'] ?? data;
      if (rawUser is Map && rawUser['id_number'] != null) {
        return AppUser.fromJson(Map<String, dynamic>.from(rawUser));
      }
    }
    return me();
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmation,
  }) async {
    try {
      await _client.post('/update-password', {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': confirmation,
      });
    } on ApiException catch (e) {
      if (e.message.trim().toLowerCase() == 'password lama tidak sesuai.') {
        throw ApiException(
          'Kata sandi saat ini tidak sesuai. Periksa kembali kata sandi lama Anda.',
          statusCode: e.statusCode,
          errors: e.errors,
        );
      }
      rethrow;
    }
  }

  Future<List<Facility>> getRuangan() async {
    final response = await _client.get('/get-ruangan');
    return _asList(response)
        .whereType<Map>()
        .map((e) => Facility.fromRuangan(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<Facility>> getAlat() async {
    final response = await _client.get('/get-alat');
    return _asList(response)
        .whereType<Map>()
        .map((e) => Facility.fromAlat(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<Facility>> getFacilities() async {
    final results = await Future.wait([getRuangan(), getAlat()]);
    return [...results[0], ...results[1]];
  }

  Future<
    List<
      ({String startTime, String endTime, String activityName, String status})
    >
  >
  getJadwalFasilitas({
    required bool isRoom,
    required int id,
    required DateTime date,
  }) async {
    String two(int value) => value.toString().padLeft(2, '0');
    final dateStr = '${date.year}-${two(date.month)}-${two(date.day)}';
    final path = isRoom
        ? '/jadwal-ruangan/$id/$dateStr'
        : '/jadwal-alat/$id/$dateStr';
    final response = await _client.get(path);
    return _asList(response)
        .whereType<Map>()
        .map((raw) {
          final item = Map<String, dynamic>.from(raw);
          String shortTime(dynamic value) {
            final text = '${value ?? ''}'.trim();
            return text.length >= 5 ? text.substring(0, 5) : text;
          }

          return (
            startTime: shortTime(item['start_time'] ?? item['jam_mulai']),
            endTime: shortTime(item['end_time'] ?? item['jam_selesai']),
            activityName:
                '${item['activity_name'] ?? item['name_kegiatan'] ?? 'Terjadwal'}'
                    .trim(),
            status:
                '${item['approval_status'] ?? item['status_konfirmasi'] ?? 'pending'}'
                    .trim()
                    .toLowerCase(),
          );
        })
        .where((e) => e.startTime.isNotEmpty && e.endTime.isNotEmpty)
        .toList();
  }

  Future<List<Map<String, dynamic>>> getProgramStudi() async {
    final response = await _client.get('/get-program-studi');
    return _asList(response)
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<List<Map<String, dynamic>>> getPenanggungJawab() async {
    final response = await _client.get('/penanggung-jawab');
    final data = _unwrap(response);
    if (data is Map && data['penanggung_jawab'] is List) {
      return (data['penanggung_jawab'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return _asList(response)
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<Map<String, dynamic>> createPeminjaman({
    required String nameKegiatan,
    required String jenisKegiatan,
    required DateTime tanggal,
    required String jamMulai,
    required String jamSelesai,
    required String idNumberPenanggungJawab,
    int? idRuangan,
    int? idAlat,
    DateTime? tanggalSelesai,
    String? keterangan,
  }) async {
    String two(int value) => value.toString().padLeft(2, '0');
    String fmt(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';
    final date = fmt(tanggal);
    final endDate = fmt(tanggalSelesai ?? tanggal);
    final activityType = switch (jenisKegiatan.trim().toLowerCase()) {
      'akademik' || 'academic' => 'academic',
      _ => 'non-academic',
    };

    final response = await _client.post('/peminjaman', {
      'activity_name': nameKegiatan,
      'activity_type': activityType,
      'activity_date': date,
      'start_date': date,
      'end_date': endDate,
      'start_time': jamMulai,
      'end_time': jamSelesai,
      'notes': keterangan,
      'room_id': ?idRuangan,
      'equipment_id': ?idAlat,
      'id_number_penanggungjawab': idNumberPenanggungJawab,
    });
    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    return const {};
  }

  Future<List<LoanRecord>> getRiwayat() async {
    final response = await _client.get('/riwayat');
    final records = _asList(response)
        .whereType<Map>()
        .map((e) => LoanRecord.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    records.sort((a, b) {
      final dateCmp = b.submittedAt.compareTo(a.submittedAt);
      return dateCmp != 0 ? dateCmp : b.dbId.compareTo(a.dbId);
    });
    return records;
  }

  Future<void> cancelPeminjaman(int id) async {
    await _client.post('/peminjaman-batal/$id');
  }

  Future<List<AppNotification>> getNotifications() async {
    final response = await _client.get('/notifications');
    return _asList(response)
        .whereType<Map>()
        .map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<int> getUnreadNotificationCount() async {
    final response = await _client.get('/notifications/unread-count');
    final data = _unwrap(response);
    if (data is Map) return int.tryParse('${data['count']}') ?? 0;
    return 0;
  }

  Future<void> markNotificationRead(int id) async {
    await _client.post('/notifications/$id/read');
  }

  Future<void> markAllNotificationsRead() async {
    await _client.post('/notifications/read-all');
  }
}
