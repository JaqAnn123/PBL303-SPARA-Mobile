import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spara_mobile/models/app_user.dart';
import 'package:spara_mobile/services/api_client.dart';
import 'package:spara_mobile/services/local_notification_service.dart';
import 'package:spara_mobile/services/notification_center.dart';
import 'package:spara_mobile/services/session.dart';

/// User contoh yang dipakai seluruh widget test.
const Map<String, dynamic> testUserJson = {
  'id_number': '2021101001',
  'name': 'Rajiv Tajusa David',
  'email': 'rajivcream@gmail.com',
  'phone_number': '+62 812-3456-7890',
  'role': 'mahasiswa',
  'profile_picture': null,
  'study_program_id': 103,
};

const List<Map<String, dynamic>> testProgramStudi = [
  {
    'study_program_id': 101,
    'study_program_name': 'S1 Teknik Informatika',
    'department_name': 'Teknik Informatika',
  },
  {
    'study_program_id': 103,
    'study_program_name': 'D3 Teknik Informatika',
    'department_name': 'Teknik Informatika',
  },
  {
    'study_program_id': 201,
    'study_program_name': 'D4 Teknik Mesin',
    'department_name': 'Teknik Mesin',
  },
];

const List<Map<String, dynamic>> testRuangan = [
  {
    'id': 1,
    'kode_ruangan': 'RG-101',
    'name_ruangan': 'Workspace Virtual Reality',
    'kapasitas': 30,
    'name_gedung': 'Gedung A',
    'nomor_lantai': 2,
    'status_ruangan': 'tersedia',
    'fasilitas': ['Proyektor', 'AC', 'WiFi'],
    'deskripsi_ruangan': 'Ruang kolaborasi dengan perangkat VR.',
    'path_foto': null,
    'pic': 'Andi Wijaya',
  },
  {
    'id': 2,
    'kode_ruangan': 'RG-102',
    'name_ruangan': 'Ruang Seminar R.302',
    'kapasitas': 60,
    'name_gedung': 'Gedung B',
    'nomor_lantai': 3,
    'status_ruangan': 'tersedia',
    'fasilitas': ['Proyektor', 'Sound System', 'AC'],
    'deskripsi_ruangan': 'Ruang seminar kapasitas besar.',
    'path_foto': null,
    'pic': 'Andi Wijaya',
  },
  {
    'id': 3,
    'kode_ruangan': 'RG-103',
    'name_ruangan': 'Ruang Kelas A.101',
    'kapasitas': 40,
    'name_gedung': 'Gedung A',
    'nomor_lantai': 1,
    'status_ruangan': 'tersedia',
    'fasilitas': ['Proyektor', 'Whiteboard'],
    'deskripsi_ruangan': 'Ruang kelas reguler.',
    'path_foto': null,
    'pic': 'Andi Wijaya',
  },
  {
    'id': 4,
    'kode_ruangan': 'RG-104',
    'name_ruangan': 'Ruang Rapat B.201',
    'kapasitas': 20,
    'name_gedung': 'Gedung B',
    'nomor_lantai': 2,
    'status_ruangan': 'tersedia',
    'fasilitas': ['TV', 'AC', 'WiFi'],
    'deskripsi_ruangan': 'Ruang rapat kecil.',
    'path_foto': null,
    'pic': 'Andi Wijaya',
  },
];

const List<Map<String, dynamic>> testAlat = [
  {
    'id': 1,
    'kode_alat': 'AL01',
    'name_alat': 'Proyektor Epson 4K',
    'status_alat': 'tersedia',
    'deskripsi_alat': 'Proyektor resolusi tinggi.',
    'path_foto': null,
    'pic': 'Andi Wijaya',
  },
  {
    'id': 2,
    'kode_alat': 'AL02',
    'name_alat': 'Kamera Sony A6400',
    'status_alat': 'tersedia',
    'deskripsi_alat': 'Kamera mirrorless untuk dokumentasi.',
    'path_foto': null,
    'pic': 'Andi Wijaya',
  },
  {
    'id': 3,
    'kode_alat': 'AL03',
    'name_alat': 'Tripod Kamera',
    'status_alat': 'tersedia',
    'deskripsi_alat': 'Tripod kamera serbaguna.',
    'path_foto': null,
    'pic': 'Andi Wijaya',
  },
  {
    'id': 4,
    'kode_alat': 'AL04',
    'name_alat': 'Proyektor Epson EB-X06',
    'status_alat': 'tersedia',
    'deskripsi_alat': 'Proyektor portabel.',
    'path_foto': null,
    'pic': 'Andi Wijaya',
  },
];

const List<Map<String, dynamic>> testPenanggungJawab = [
  {'id_number': '19900001', 'name': 'Budi Santoso'},
  {'id_number': '19900003', 'name': 'Ahmad Rizal'},
];

List<Map<String, dynamic>> testRiwayat = _initialRiwayat();

List<Map<String, dynamic>> _initialRiwayat() {
  final year = DateTime.now().year;
  return [
  {
    'loan_id': 11,
    'equipment_id': 2,
    'room_id': null,
    'peminjam': 'Rajiv Tajusa David',
    'phone_peminjam': '081234567890',
    'activity_name': 'Sesi foto dokumentasi',
    'activity_type': 'academic',
    'activity_date': '$year-10-10',
    'start_date': null,
    'end_date': null,
    'start_time': '08:00:00',
    'end_time': '10:00:00',
    'notes': 'Dokumentasi kegiatan kampus',
    'head_reason': null,
    'equipment': 'Kamera Sony A6400',
    'room': null,
    'pic': 'Andi Wijaya',
    'phone_pic': '081234567891',
    'approval_status': 'pending',
    'persetujuans': [
      {
        'id': 101,
        'loan_id': 11,
        'approval_status': 'pending',
        'rejection_reason': null,
        'approver': 'Budi Santoso',
        'approver_role': 'lecturer',
        'approver_phone': '081200000002',
      },
    ],
    'created_on': '2026-10-10T01:00:00.000000Z',
  },
  {
    'loan_id': 10,
    'equipment_id': null,
    'room_id': 2,
    'peminjam': 'Rajiv Tajusa David',
    'phone_peminjam': '081234567890',
    'activity_name': 'Seminar internal',
    'activity_type': 'academic',
    'activity_date': '$year-10-09',
    'start_date': null,
    'end_date': null,
    'start_time': '13:00:00',
    'end_time': '15:00:00',
    'notes': 'Seminar himpunan mahasiswa',
    'head_reason': null,
    'equipment': null,
    'room': 'Ruang Seminar R.302',
    'pic': 'Andi Wijaya',
    'phone_pic': '081234567891',
    'approval_status': 'approved',
    'persetujuans': [],
    'created_on': '2026-10-09T02:00:00.000000Z',
  },
  {
    'loan_id': 9,
    'equipment_id': 4,
    'room_id': null,
    'peminjam': 'Rajiv Tajusa David',
    'phone_peminjam': '081234567890',
    'activity_name': 'Presentasi kelas',
    'activity_type': 'academic',
    'activity_date': '$year-10-08',
    'start_date': null,
    'end_date': null,
    'start_time': '09:00:00',
    'end_time': '11:00:00',
    'notes': null,
    'head_reason': null,
    'equipment': 'Proyektor Epson EB-X06',
    'room': null,
    'pic': 'Andi Wijaya',
    'phone_pic': '081234567891',
    'approval_status': 'pending',
    'persetujuans': [],
    'created_on': '2026-10-08T03:00:00.000000Z',
  },
  {
    'loan_id': 8,
    'equipment_id': null,
    'room_id': 1,
    'peminjam': 'Rajiv Tajusa David',
    'phone_peminjam': '081234567890',
    'activity_name': 'Latihan VR',
    'activity_type': 'non-academic',
    'activity_date': '$year-10-07',
    'start_date': null,
    'end_date': null,
    'start_time': '10:00:00',
    'end_time': '12:00:00',
    'notes': null,
    'head_reason': null,
    'equipment': null,
    'room': 'Workspace Virtual Reality',
    'pic': 'Andi Wijaya',
    'phone_pic': '081234567891',
    'approval_status': 'pending',
    'persetujuans': [],
    'created_on': '2026-10-07T04:00:00.000000Z',
  },
  {
    'loan_id': 7,
    'equipment_id': 3,
    'room_id': null,
    'peminjam': 'Rajiv Tajusa David',
    'phone_peminjam': '081234567890',
    'activity_name': 'Perekaman video',
    'activity_type': 'non-academic',
    'activity_date': '$year-10-06',
    'start_date': null,
    'end_date': null,
    'start_time': '14:00:00',
    'end_time': '16:00:00',
    'notes': null,
    'head_reason': null,
    'equipment': 'Tripod Kamera',
    'room': null,
    'pic': 'Andi Wijaya',
    'phone_pic': '081234567891',
    'approval_status': 'approved',
    'persetujuans': [],
    'created_on': '2026-10-06T05:00:00.000000Z',
  },
  {
    'loan_id': 6,
    'equipment_id': 2,
    'room_id': null,
    'peminjam': 'Rajiv Tajusa David',
    'phone_peminjam': '081234567890',
    'activity_name': 'Dokumentasi lomba',
    'activity_type': 'non-academic',
    'activity_date': '$year-10-05',
    'start_date': null,
    'end_date': null,
    'start_time': '08:00:00',
    'end_time': '09:00:00',
    'notes': null,
    'head_reason': null,
    'equipment': 'Kamera Canon EOS M50',
    'room': null,
    'pic': 'Andi Wijaya',
    'phone_pic': '081234567891',
    'approval_status': 'rejected',
    'persetujuans': [],
    'created_on': '2026-10-05T06:00:00.000000Z',
  },
];
}

/// Notifikasi palsu; bisa diubah di dalam test untuk mensimulasikan notifikasi
/// baru saat polling berjalan.
List<Map<String, dynamic>> testNotifications = _initialNotifications();

List<Map<String, dynamic>> _initialNotifications() => [
  {
    'id': 21,
    'id_number': '2021101001',
    'type': 'approved',
    'title': 'Peminjaman Disetujui',
    'message': 'Peminjaman Ruang Seminar R.302 telah disetujui.',
    'loan_id': 10,
    'read_at': null,
    'created_at': '2026-10-30T06:00:00.000000Z',
  },
  {
    'id': 22,
    'id_number': '2021101001',
    'type': 'progress',
    'title': 'Persetujuan Diproses',
    'message': 'Kamera Sony A6400 menunggu persetujuan tahap berikutnya.',
    'loan_id': 11,
    'read_at': null,
    'created_at': '2026-10-30T05:00:00.000000Z',
  },
  {
    'id': 20,
    'id_number': '2021101001',
    'type': 'rejected',
    'title': 'Peminjaman Ditolak',
    'message': 'Peminjaman Proyektor Epson EB-X06 ditolak oleh PIC.',
    'loan_id': 9,
    'read_at': '2026-10-29T08:00:00.000000Z',
    'created_at': '2026-10-29T07:00:00.000000Z',
  },
];

http.Response _json(Object body, [int statusCode = 200]) {
  return http.Response(
    jsonEncode(body),
    statusCode,
    headers: const {'content-type': 'application/json; charset=utf-8'},
  );
}

Map<String, dynamic> _userWith(Map<String, dynamic> overrides) => {
  ...testUserJson,
  ...overrides,
};

/// Client HTTP palsu yang meniru response backend SPARA.
MockClient createMockClient() {
  return MockClient((request) async {
    final path = request.url.path;
    final method = request.method;

    Map<String, dynamic> body() {
      if (request.body.isEmpty) return const {};
      final decoded = jsonDecode(request.body);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : const {};
    }

    if (method == 'POST' && path.endsWith('/login')) {
      final payload = body();
      if (payload['password'] != 'password') {
        return _json({'message': 'Kredensial tidak valid.'}, 401);
      }
      return _json({
        'access_token': 'test-token',
        'token_type': 'bearer',
        'user': testUserJson,
      });
    }

    if (method == 'POST' && path.endsWith('/register')) {
      return _json({'message': 'Registrasi berhasil.'}, 201);
    }

    if (method == 'POST' && path.endsWith('/logout')) {
      return _json({'message': 'Berhasil logout.'});
    }

    if (path.endsWith('/me')) {
      return _json({
        'data': {'user': testUserJson},
      });
    }

    if (method == 'POST' && path.endsWith('/update-profile-photo')) {
      return _json({
        'message': 'Foto profil berhasil diperbarui',
        'user': _userWith({
          'profile_picture':
              'http://127.0.0.1:8000/storage/profile_picture/test.png',
        }),
      });
    }

    if (method == 'POST' && path.endsWith('/update-password')) {
      return _json({'message': 'Kata sandi berhasil diperbarui.'});
    }

    if (path.endsWith('/get-ruangan')) {
      return _json({'data': testRuangan});
    }

    if (path.endsWith('/get-alat')) {
      return _json({'data': testAlat});
    }

    if (path.endsWith('/get-program-studi')) {
      return _json({'data': testProgramStudi});
    }

    if (path.endsWith('/penanggung-jawab')) {
      return _json({'penanggung_jawab': testPenanggungJawab});
    }

    if (path.endsWith('/riwayat')) {
      return _json({
        'message': 'Riwayat peminjaman berhasil diambil.',
        'data': testRiwayat,
      });
    }

    if (path.endsWith('/notifications/unread-count')) {
      final unread = testNotifications
          .where((item) => item['read_at'] == null)
          .length;
      return _json({'count': unread});
    }

    if (method == 'POST' && path.endsWith('/notifications/read-all')) {
      for (final item in testNotifications) {
        item['read_at'] ??= '2026-10-30T12:00:00.000000Z';
      }
      return _json({'message': 'Semua notifikasi dibaca'});
    }

    if (method == 'POST' && path.endsWith('/read')) {
      final match = RegExp(r'/notifications/(\d+)/read$').firstMatch(path);
      final id = int.tryParse(match?.group(1) ?? '');
      for (final item in testNotifications) {
        if (item['id'] == id) {
          item['read_at'] = '2026-10-30T12:00:00.000000Z';
        }
      }
      return _json({'message': 'Berhasil ditandai dibaca'});
    }

    if (path.endsWith('/notifications')) {
      return _json({'data': testNotifications});
    }

    if (method == 'POST' && path.contains('/peminjaman-batal/')) {
      final match = RegExp(r'/peminjaman-batal/(\d+)$').firstMatch(path);
      final id = int.tryParse(match?.group(1) ?? '');
      for (final item in testRiwayat) {
        if (item['loan_id'] == id) {
          item['approval_status'] = 'cancelled';
        }
      }
      return _json({'message': 'Loan cancelled successfully.'});
    }

    if (method == 'POST' && path.endsWith('/peminjaman')) {
      final payload = body();
      final roomId = payload['room_id'];
      final equipmentId = payload['equipment_id'];
      String? roomName;
      String? equipmentName;
      if (roomId != null) {
        final match = testRuangan.where((r) => r['id'] == roomId).firstOrNull;
        roomName = match?['name_ruangan'] as String?;
      }
      if (equipmentId != null) {
        final match = testAlat.where((a) => a['id'] == equipmentId).firstOrNull;
        equipmentName = match?['name_alat'] as String?;
      }
      final nextId =
          testRiwayat.fold<int>(0, (max, e) => (e['loan_id'] as int) > max ? (e['loan_id'] as int) : max) +
          1;
      final created = <String, dynamic>{
        'loan_id': nextId,
        'equipment_id': equipmentId,
        'room_id': roomId,
        'peminjam': testUserJson['name'],
        'phone_peminjam': testUserJson['phone_number'],
        'activity_name': payload['activity_name'],
        'activity_type': payload['activity_type'],
        'activity_date': payload['activity_date'],
        'start_date': payload['start_date'],
        'end_date': payload['end_date'],
        'start_time': '${payload['start_time']}:00',
        'end_time': '${payload['end_time']}:00',
        'notes': payload['notes'],
        'head_reason': null,
        'equipment': equipmentName,
        'room': roomName,
        'pic': 'Andi Wijaya',
        'phone_pic': '081234567891',
        'approval_status': 'pending',
        'persetujuans': [],
        'created_on': DateTime.now().toIso8601String(),
      };
      testRiwayat.insert(0, created);
      return _json({
        'message': 'Loan submitted successfully.',
        'peminjaman': created,
      }, 201);
    }

    return _json({'message': 'Endpoint tidak dikenal: $path'}, 404);
  });
}

/// Siapkan sesi login + client HTTP palsu sebelum widget di-pump.
Future<void> setUpTestApi() async {
  SharedPreferences.setMockInitialValues({});
  Session.instance.resetForTesting();
  ApiClient.instance.resetForTesting();
  ApiClient.instance.httpClient = createMockClient();
  NotificationCenter.instance.stop();
  LocalNotificationService.instance.disableForTesting();
  testRiwayat = _initialRiwayat();
  testNotifications = _initialNotifications();
  await Session.instance.save(
    token: 'test-token',
    user: AppUser.fromJson(testUserJson),
  );
}

/// Bersihkan state global setelah test selesai.
void tearDownTestApi() {
  NotificationCenter.instance.stop();
  LocalNotificationService.instance.resetForTesting();
  Session.instance.resetForTesting();
  ApiClient.instance.resetForTesting();
}
