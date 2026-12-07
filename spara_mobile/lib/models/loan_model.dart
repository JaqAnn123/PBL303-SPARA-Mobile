/// Status persetujuan peminjaman sesuai enum tabel `loans` di backend.
enum LoanStatus {
  pending('Menunggu', 'Menunggu Persetujuan'),
  approved('Disetujui', 'Disetujui'),
  rejected('Ditolak', 'Ditolak'),
  cancelled('Dibatalkan', 'Dibatalkan');

  const LoanStatus(this.label, this.dashboardLabel);

  final String label;
  final String dashboardLabel;

  static LoanStatus fromRaw(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'approved':
      case 'disetujui':
        return LoanStatus.approved;
      case 'rejected':
      case 'ditolak':
        return LoanStatus.rejected;
      case 'cancelled':
      case 'dibatalkan':
        return LoanStatus.cancelled;
      default:
        return LoanStatus.pending;
    }
  }
}

/// Satu tahap persetujuan dalam `persetujuans` dari `PeminjamanResource`.
class LoanApprovalStep {
  const LoanApprovalStep({
    required this.id,
    required this.status,
    this.approverName,
    this.approverRole,
    this.approverPhone,
    this.rejectionReason,
  });

  final int id;
  final LoanStatus status;
  final String? approverName;
  final String? approverRole;
  final String? approverPhone;
  final String? rejectionReason;

  String get roleLabel {
    switch (approverRole?.toLowerCase()) {
      case 'lecturer':
        return 'Penanggung Jawab';
      case 'pic':
        return 'PIC Fasilitas';
      case 'admin':
        return 'Admin SBUM';
      case 'head':
      case 'kepala':
        return 'Kepala SBUM';
      default:
        return (approverName == null || approverName!.isEmpty)
            ? 'Admin SBUM'
            : approverRole!;
    }
  }

  factory LoanApprovalStep.fromJson(Map<String, dynamic> json) {
    return LoanApprovalStep(
      id: _asInt(json['id']),
      status: LoanStatus.fromRaw(
        '${json['approval_status'] ?? json['status_persetujuan'] ?? 'pending'}',
      ),
      approverName: _nonEmpty(json['approver'] ?? json['penyetuju']),
      approverRole: _nonEmpty(json['approver_role'] ?? json['role_penyetuju']),
      approverPhone: _nonEmpty(json['approver_phone'] ?? json['phone_penyetuju']),
      rejectionReason: _nonEmpty(json['rejection_reason']),
    );
  }
}

/// Model peminjaman yang disinkronkan dengan `PeminjamanResource` backend.
class LoanRecord {
  const LoanRecord({
    required this.dbId,
    required this.isEquipment,
    required this.facilityName,
    required this.activityName,
    required this.activityType,
    required this.status,
    required this.scheduledAt,
    required this.submittedAt,
    required this.startTime,
    required this.endTime,
    required this.borrowerName,
    required this.picName,
    this.roomId,
    this.equipmentId,
    this.endDate,
    this.notes,
    this.headReason,
    this.picPhone,
    this.approvals = const [],
  });

  final int dbId;
  final int? roomId;
  final int? equipmentId;
  final bool isEquipment;
  final String facilityName;
  final String activityName;
  final String activityType;
  final LoanStatus status;
  final DateTime scheduledAt;
  final DateTime? endDate;
  final DateTime submittedAt;
  final String startTime;
  final String endTime;
  final String borrowerName;
  final String picName;
  final String? picPhone;
  final String? notes;
  final String? headReason;
  final List<LoanApprovalStep> approvals;

  String get code => 'REQ-${scheduledAt.year}-${dbId.toString().padLeft(3, '0')}';

  String get timeSlot => '$startTime-$endTime';

  bool get isPending => status == LoanStatus.pending;

  bool get isApproved => status == LoanStatus.approved;

  String get activityTypeLabel {
    switch (activityType.trim().toLowerCase()) {
      case 'academic':
      case 'akademik':
        return 'Akademik';
      case 'non-academic':
      case 'non-akademik':
        return 'Non-Akademik';
      default:
        return activityType;
    }
  }

  LoanRecord copyWith({LoanStatus? status}) {
    return LoanRecord(
      dbId: dbId,
      roomId: roomId,
      equipmentId: equipmentId,
      isEquipment: isEquipment,
      facilityName: facilityName,
      activityName: activityName,
      activityType: activityType,
      status: status ?? this.status,
      scheduledAt: scheduledAt,
      endDate: endDate,
      submittedAt: submittedAt,
      startTime: startTime,
      endTime: endTime,
      borrowerName: borrowerName,
      picName: picName,
      picPhone: picPhone,
      notes: notes,
      headReason: headReason,
      approvals: approvals,
    );
  }

  factory LoanRecord.fromJson(Map<String, dynamic> json) {
    final dbId = _asInt(json['loan_id'] ?? json['id_peminjaman']);
    final equipmentId = _asNullableInt(json['equipment_id'] ?? json['id_alat']);
    final roomId = _asNullableInt(json['room_id'] ?? json['id_ruangan']);
    final equipmentName = _nonEmpty(json['equipment'] ?? json['alat']);
    final roomName = _nonEmpty(json['room'] ?? json['ruangan']);
    final isEquipment =
        equipmentId != null || (roomId == null && equipmentName != null);
    final facilityName = isEquipment
        ? (equipmentName ?? roomName ?? '-')
        : (roomName ?? equipmentName ?? '-');

    final scheduledAt = _parseDate(
      json['start_date'] ??
          json['tanggal_mulai'] ??
          json['activity_date'] ??
          json['hari_tanggal'],
    );
    final endDate = _tryParseDate(json['end_date'] ?? json['tanggal_selesai']);
    final submittedAt = _parseDate(
      json['created_on'] ?? json['dibuat_pada'] ?? json['created_at'],
      fallback: scheduledAt,
    );

    final rawApprovals = json['persetujuans'];
    final approvals = rawApprovals is List
        ? rawApprovals
              .whereType<Map>()
              .map((e) => LoanApprovalStep.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : const <LoanApprovalStep>[];

    return LoanRecord(
      dbId: dbId,
      roomId: roomId,
      equipmentId: equipmentId,
      isEquipment: isEquipment,
      facilityName: facilityName,
      activityName:
          _nonEmpty(json['activity_name'] ?? json['name_kegiatan']) ?? '-',
      activityType:
          _nonEmpty(json['activity_type'] ?? json['jenis_kegiatan']) ?? '-',
      status: LoanStatus.fromRaw(
        '${json['approval_status'] ?? json['status_persetujuan'] ?? 'pending'}',
      ),
      scheduledAt: scheduledAt,
      endDate: endDate,
      submittedAt: submittedAt,
      startTime: _shortTime(json['start_time'] ?? json['jam_mulai']),
      endTime: _shortTime(json['end_time'] ?? json['jam_selesai']),
      borrowerName: _nonEmpty(json['peminjam']) ?? '-',
      picName: _nonEmpty(json['pic']) ?? '-',
      picPhone: _nonEmpty(json['phone_pic']),
      notes: _nonEmpty(json['notes'] ?? json['keterangan']),
      headReason: _nonEmpty(json['head_reason']),
      approvals: approvals,
    );
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse('$value') ?? 0;
}

int? _asNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse('$value');
}

String? _nonEmpty(dynamic value) {
  if (value == null) return null;
  final text = '$value'.trim();
  return text.isEmpty ? null : text;
}

String _shortTime(dynamic value) {
  final raw = '${value ?? ''}'.trim();
  if (raw.length >= 5) return raw.substring(0, 5);
  return raw.isEmpty ? '00:00' : raw;
}

DateTime? _tryParseDate(dynamic value) {
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value.trim())?.toLocal();
  }
  return null;
}

DateTime _parseDate(dynamic value, {DateTime? fallback}) {
  return _tryParseDate(value) ?? fallback ?? DateTime.now();
}
