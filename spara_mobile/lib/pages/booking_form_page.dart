import 'package:flutter/material.dart';

import '../models/facility_model.dart';
import '../services/api_client.dart';
import '../services/session.dart';
import '../services/spara_api.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../widgets/facility_image.dart';

typedef _PjOption = ({String idNumber, String name});

/// Form pengajuan peminjaman (ruangan maupun peralatan).
///
/// Menggunakan pemilih rentang tanggal langsung (ala aplikasi booking)
/// sehingga peminjaman 1 hari maupun multi-hari dipilih dalam satu kalender.
class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key, required this.facility});

  final Facility facility;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  static const Color _green = Color(0xFF197B47);
  static const List<String> _jenisOptions = ['akademik', 'non-akademik'];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _keteranganController = TextEditingController();

  String _jenisKegiatan = 'akademik';
  DateTime? _tanggal;
  DateTime? _tanggalSelesai;
  TimeOfDay? _jamMulai;
  TimeOfDay? _jamSelesai;
  String? _pjId;
  String _pjName = '';
  List<_PjOption> _pjOptions = const [];
  bool _loadingPj = true;
  List<({String startTime, String endTime, String activityName, String status})>
  _scheduleSlots = const [];
  bool _loadingSchedule = false;
  bool _submitting = false;
  String? _error;

  Facility get _facility => widget.facility;
  bool get _isRoom => _facility.type == 'Ruangan';

  @override
  void initState() {
    super.initState();
    final current = Session.instance.user;
    if (current != null && _isEligiblePj(current.role)) {
      _pjId = current.idNumber;
      _pjName = current.name;
    }
    _loadPenanggungJawab();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  String _two(int value) => value.toString().padLeft(2, '0');

  String _fmtDate(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

  String _fmtShortDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  String _fmtTime(TimeOfDay t) => '${_two(t.hour)}:${_two(t.minute)}';

  int _minutes(TimeOfDay t) => t.hour * 60 + t.minute;

  bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool get _isSameDay {
    if (_tanggal == null || _tanggalSelesai == null) return true;
    return _isSameDate(_tanggal!, _tanggalSelesai!);
  }

  int get _dayCount {
    final start = _tanggal;
    if (start == null) return 0;
    final end = _tanggalSelesai ?? start;
    return end.difference(start).inDays + 1;
  }

  String get _dateLabel {
    final start = _tanggal;
    if (start == null) return '';
    final end = _tanggalSelesai ?? start;
    if (_isSameDate(start, end)) return _fmtDate(start);
    return '${_fmtDate(start)} s/d ${_fmtDate(end)}';
  }

  static bool _isEligiblePj(String role) =>
      role == 'lecturer' || role == 'pic';

  Future<void> _loadPenanggungJawab() async {
    final options = <_PjOption>[];
    final current = Session.instance.user;
    final currentIsPj = current != null && _isEligiblePj(current.role);
    if (currentIsPj) {
      options.add((idNumber: current.idNumber, name: current.name));
    }

    try {
      final list = await SparaApi.instance.getPenanggungJawab();
      for (final item in list) {
        final id = '${item['id_number'] ?? ''}'.trim();
        final name = '${item['name'] ?? ''}'.trim();
        if (id.isEmpty) continue;
        if (options.any((o) => o.idNumber == id)) continue;
        options.add((idNumber: id, name: name.isEmpty ? id : name));
      }
    } catch (_) {
      // Daftar PJ gagal dimuat: form tetap bisa dipakai jika user berhak.
    }

    if (!mounted) return;
    setState(() {
      _pjOptions = options;
      _loadingPj = false;
      if (_pjId == null && currentIsPj) {
        _pjId = current.idNumber;
        _pjName = current.name;
      }
    });
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastDate = today.add(const Duration(days: 90));

    final initialStart =
        (_tanggal != null && !_tanggal!.isBefore(today)) ? _tanggal! : today;
    final initialEnd =
        (_tanggalSelesai != null && !_tanggalSelesai!.isBefore(initialStart))
            ? _tanggalSelesai!
            : initialStart;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: lastDate,
      initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
      helpText: 'Pilih Tanggal Mulai & Selesai',
      saveText: 'OK',
      fieldStartLabelText: 'Mulai',
      fieldEndLabelText: 'Selesai',
      builder: (context, child) {
        final base = Theme.of(context);
        return Theme(
          data: base.copyWith(
            colorScheme: base.colorScheme.copyWith(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              secondary: AppColors.accentTeal,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null || !mounted) return;

    final start = DateTime(
      picked.start.year,
      picked.start.month,
      picked.start.day,
    );
    final end = DateTime(picked.end.year, picked.end.month, picked.end.day);

    setState(() {
      _tanggal = start;
      _tanggalSelesai = end;
      if (_isSameDate(start, end) &&
          _jamMulai != null &&
          _jamSelesai != null &&
          _minutes(_jamSelesai!) <= _minutes(_jamMulai!)) {
        _error =
            'Di hari yang sama, jam selesai harus setelah jam mulai (${_fmtTime(_jamMulai!)}).';
      } else {
        _error = null;
      }
    });
    _loadSchedule(start);
  }

  Future<void> _loadSchedule(DateTime date) async {
    final dbId = _facility.dbId;
    if (dbId == null) return;
    setState(() {
      _loadingSchedule = true;
      _scheduleSlots = const [];
    });
    try {
      final slots = await SparaApi.instance.getJadwalFasilitas(
        isRoom: _isRoom,
        id: dbId,
        date: date,
      );
      if (!mounted) return;
      setState(() {
        _scheduleSlots = slots
            .where((s) => s.status != 'rejected' && s.status != 'ditolak')
            .toList();
        _loadingSchedule = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingSchedule = false);
    }
  }

  bool get _hasConfirmedConflict {
    if (_jamMulai == null || _jamSelesai == null) return false;
    final start = _fmtTime(_jamMulai!);
    final end = _fmtTime(_jamSelesai!);

    return _scheduleSlots.any((slot) {
      if (slot.status != 'approved' && slot.status != 'disetujui') {
        return false;
      }
      if (_isSameDay) {
        return start.compareTo(slot.endTime) < 0 &&
            end.compareTo(slot.startTime) > 0;
      }
      return slot.endTime.compareTo(start) > 0;
    });
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart
          ? (_jamMulai ?? const TimeOfDay(hour: 8, minute: 0))
          : (_jamSelesai ?? const TimeOfDay(hour: 10, minute: 0)),
    );
    if (picked == null || !mounted) return;

    if (!isStart &&
        _isSameDay &&
        _jamMulai != null &&
        _minutes(picked) <= _minutes(_jamMulai!)) {
      setState(() {
        _error =
            'Di hari yang sama, jam selesai tidak bisa sebelum atau sama dengan jam mulai (${_fmtTime(_jamMulai!)}).';
      });
      return;
    }

    setState(() {
      if (isStart) {
        _jamMulai = picked;
        if (_isSameDay &&
            _jamSelesai != null &&
            _minutes(_jamSelesai!) <= _minutes(picked)) {
          _error =
              'Di hari yang sama, jam selesai harus setelah jam mulai (${_fmtTime(picked)}).';
        } else {
          _error = null;
        }
      } else {
        _jamSelesai = picked;
        _error = null;
      }
    });
  }

  Future<void> _pickPenanggungJawab() async {
    var query = '';

    final selected = await showModalBottomSheet<_PjOption>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) {
          final filtered = _pjOptions.where((o) {
            final q = query.trim().toLowerCase();
            if (q.isEmpty) return true;
            return o.name.toLowerCase().contains(q) ||
                o.idNumber.toLowerCase().contains(q);
          }).toList();

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SizedBox(
                height: 420,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: Text(
                        'Pilih Penanggung Jawab',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextField(
                        onChanged: (value) => setSheet(() => query = value),
                        decoration: InputDecoration(
                          hintText: 'Cari nama atau NIM/NIP...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          filled: true,
                          fillColor: const Color(0xFFF6F9F8),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: _loadingPj
                          ? const Center(child: CircularProgressIndicator())
                          : filtered.isEmpty
                          ? const Center(
                              child: Text(
                                'Tidak ada hasil ditemukan',
                                style: TextStyle(
                                  color: AppColors.textGrey,
                                  fontSize: 13,
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final option = filtered[index];
                                final active = option.idNumber == _pjId;
                                return ListTile(
                                  key: ValueKey('pj-option-${option.idNumber}'),
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    option.name,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: active
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  subtitle: Text(
                                    option.idNumber,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textGrey,
                                    ),
                                  ),
                                  trailing: active
                                      ? const Icon(
                                          Icons.check_circle,
                                          color: _green,
                                          size: 20,
                                        )
                                      : null,
                                  onTap: () =>
                                      Navigator.pop(sheetContext, option),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    if (selected == null) return;
    setState(() {
      _pjId = selected.idNumber;
      _pjName = selected.name;
      _error = null;
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    final formValid = _formKey.currentState?.validate() ?? false;
    String? message;
    if (!formValid) {
      message = 'Lengkapi data wajib terlebih dahulu.';
    } else if (_tanggal == null) {
      message = 'Pilih tanggal mulai dan selesai peminjaman.';
    } else if (_dayCount > 30) {
      message = 'Peminjaman maksimal 30 hari sekaligus.';
    } else if (_jamMulai == null || _jamSelesai == null) {
      message = 'Pilih jam mulai dan jam selesai.';
    } else if (_isSameDay && _minutes(_jamSelesai!) <= _minutes(_jamMulai!)) {
      message = 'Jam selesai harus setelah jam mulai di hari yang sama.';
    } else if (_hasConfirmedConflict) {
      message =
          'Jam yang dipilih bentrok dengan jadwal yang sudah disetujui. Pilih jam lain.';
    } else if (_pjId == null || _pjId!.isEmpty) {
      message = 'Pilih penanggung jawab.';
    } else if (_facility.dbId == null) {
      message = 'Data fasilitas tidak valid. Muat ulang halaman.';
    }

    if (message != null) {
      setState(() => _error = message);
      return;
    }

    setState(() => _error = null);

    final confirmed = await _showConfirmation();
    if (confirmed != true || !mounted) return;

    setState(() => _submitting = true);

    try {
      await SparaApi.instance.createPeminjaman(
        nameKegiatan: _nameController.text.trim(),
        jenisKegiatan: _jenisKegiatan,
        tanggal: _tanggal!,
        tanggalSelesai: _isSameDay ? null : _tanggalSelesai,
        jamMulai: _fmtTime(_jamMulai!),
        jamSelesai: _fmtTime(_jamSelesai!),
        idNumberPenanggungJawab: _pjId!,
        idRuangan: _isRoom ? _facility.dbId : null,
        idAlat: _isRoom ? null : _facility.dbId,
        keterangan: _keteranganController.text.trim().isEmpty
            ? null
            : _keteranganController.text.trim(),
      );

      if (!mounted) return;
      setState(() => _submitting = false);
      await _showSuccess();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = e.message;
      });
      await _showError(e.message);
    } catch (_) {
      if (!mounted) return;
      const message =
          'Gagal mengirim pengajuan karena kendala koneksi atau server. Periksa jaringan Anda lalu coba lagi.';
      setState(() {
        _submitting = false;
        _error = message;
      });
      await _showError(message);
    }
  }

  Future<bool?> _showConfirmation() {
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );

    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Konfirmasi Pengajuan',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Apakah Anda yakin ingin mengirim pengajuan ini?',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textGrey,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F9F8),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  row(_isRoom ? 'Ruangan' : 'Peralatan', _facility.name),
                  row('Kegiatan', _nameController.text.trim()),
                  row('Jenis', _jenisKegiatan),
                  row('Tanggal', _dateLabel),
                  row(
                    'Jam',
                    '${_fmtTime(_jamMulai!)} - ${_fmtTime(_jamSelesai!)}',
                  ),
                  row('PJ', _pjName),
                  if (_keteranganController.text.trim().isNotEmpty)
                    row('Keterangan', _keteranganController.text.trim()),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            style: TextButton.styleFrom(foregroundColor: AppColors.textGrey),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const ValueKey('booking-confirm'),
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: _green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
  }

  Future<void> _showSuccess() {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFE5F4EB),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                AppIcons.statusApproved,
                color: _green,
                size: 36,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pengajuan berhasil diajukan!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Status pengajuan kini menunggu persetujuan penanggung jawab dan admin/SBUM.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textGrey,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const ValueKey('booking-success-back'),
                onPressed: () => Navigator.pop(dialogContext),
                style: FilledButton.styleFrom(
                  backgroundColor: _green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Selesai'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showError(String message) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: AppColors.error),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Pengajuan gagal',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textGrey,
            height: 1.45,
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.darkTeal,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0.5,
        centerTitle: true,
        title: const Text(
          'Ajukan Peminjaman',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            _buildSummaryCard(),
            const SizedBox(height: 16),
            _buildScheduleSectionCard(),
            const SizedBox(height: 16),
            _buildDetailsSectionCard(),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.errorBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: AppColors.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomSubmitBar(),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5ECEA)),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkTeal.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 68,
              height: 68,
              child: FacilityImage(
                facility: _facility,
                fit: BoxFit.cover,
                iconSize: 30,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _facility.type,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      'Kode ${_facility.id}',
                      style: const TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  _facility.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_facility.building} • ${_facility.floor}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleSectionCard() {
    final start = _tanggal;
    final end = _tanggalSelesai ?? start;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5ECEA)),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkTeal.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            icon: Icons.calendar_month_rounded,
            title: 'Jadwal Peminjaman',
            subtitle: 'Pilih tanggal mulai & selesai dalam satu kalender',
          ),
          const SizedBox(height: 14),
          _fieldLabel('Tanggal Mulai & Selesai', required: true),
          InkWell(
            key: const ValueKey('booking-date'),
            borderRadius: BorderRadius.circular(16),
            onTap: _submitting ? null : _pickDateRange,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF7FAF9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: start != null
                      ? AppColors.primary.withValues(alpha: 0.35)
                      : const Color(0xFFDCE4E2),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _dateRangeCell(
                          label: 'Mulai',
                          value: start == null ? null : _fmtShortDate(start),
                          icon: Icons.login_rounded,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _dayCount > 30
                                ? AppColors.errorBg
                                : AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _dayCount == 0
                                ? '→'
                                : '$_dayCount Hari',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: _dayCount > 30
                                  ? AppColors.error
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _dateRangeCell(
                          label: 'Selesai',
                          value: end == null ? null : _fmtShortDate(end),
                          icon: Icons.logout_rounded,
                          alignEnd: true,
                        ),
                      ),
                    ],
                  ),
                  if (_dayCount > 30) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Maksimal peminjaman adalah 30 hari berturut-turut.',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Jam Mulai', required: true),
                    _pickerField(
                      key: const ValueKey('booking-start-time'),
                      icon: Icons.schedule_rounded,
                      hint: 'Mulai',
                      value: _jamMulai == null ? null : _fmtTime(_jamMulai!),
                      onTap: () => _pickTime(isStart: true),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Jam Selesai', required: true),
                    _pickerField(
                      key: const ValueKey('booking-end-time'),
                      icon: Icons.schedule_rounded,
                      hint: 'Selesai',
                      value:
                          _jamSelesai == null ? null : _fmtTime(_jamSelesai!),
                      onTap: () => _pickTime(isStart: false),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!_isSameDay) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 14,
                  color: AppColors.primary.withValues(alpha: 0.85),
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Karena beda hari, jam selesai boleh lebih awal dari jam mulai di hari pertama.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textGrey,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (_tanggal != null &&
              (_loadingSchedule || _scheduleSlots.isNotEmpty)) ...[
            const SizedBox(height: 12),
            _buildSchedulePreview(),
          ],
        ],
      ),
    );
  }

  Widget _dateRangeCell({
    required String label,
    required String? value,
    required IconData icon,
    bool alignEnd = false,
  }) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!alignEnd) ...[
              Icon(icon, size: 13, color: AppColors.primary),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textGrey,
                ),
              ),
            ),
            if (alignEnd) ...[
              const SizedBox(width: 4),
              Icon(icon, size: 13, color: AppColors.primary),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value ?? 'Pilih tanggal',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: value == null ? AppColors.textGrey : AppColors.textDark,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsSectionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5ECEA)),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkTeal.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            icon: Icons.assignment_outlined,
            title: 'Detail Pengajuan',
            subtitle: 'Lengkapi informasi kegiatan dan penanggung jawab',
          ),
          const SizedBox(height: 14),
          _fieldLabel('Jenis Kegiatan', required: true),
          DropdownButtonFormField<String>(
            key: const ValueKey('booking-jenis'),
            initialValue: _jenisKegiatan,
            decoration: _inputDecoration(null),
            items: [
              for (final option in _jenisOptions)
                DropdownMenuItem(value: option, child: Text(option)),
            ],
            onChanged: _submitting
                ? null
                : (value) => setState(() {
                    _jenisKegiatan = value ?? 'akademik';
                  }),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Nama Kegiatan', required: true),
          TextFormField(
            key: const ValueKey('booking-name'),
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration('Contoh: Seminar Himpunan'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Nama kegiatan wajib diisi.';
              }
              if (value.trim().length > 255) {
                return 'Nama kegiatan maksimal 255 karakter.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          _fieldLabel('Penanggung Jawab', required: true),
          _buildPjField(),
          const SizedBox(height: 14),
          _fieldLabel('Keterangan'),
          TextFormField(
            key: const ValueKey('booking-keterangan'),
            controller: _keteranganController,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: _inputDecoration(
              'Tuliskan keterangan tambahan jika diperlukan...',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSubmitBar() {
    final hasDate = _tanggal != null;
    final hasTime = _jamMulai != null && _jamSelesai != null;
    final summary = hasDate
        ? (hasTime
            ? '$_dayCount Hari • ${_fmtTime(_jamMulai!)}–${_fmtTime(_jamSelesai!)}'
            : '$_dayCount Hari • Pilih jam')
        : 'Belum pilih jadwal';

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: Color(0xFFE6ECEA))),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkTeal.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan Jadwal',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    summary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 6,
              child: SizedBox(
                height: 48,
                child: FilledButton(
                  key: const ValueKey('booking-submit'),
                  onPressed: _submitting ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _submitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Ajukan Peminjaman',
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textGrey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSchedulePreview() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _hasConfirmedConflict
            ? const Color(0xFFFFF3F2)
            : const Color(0xFFF6F9F8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _hasConfirmedConflict
              ? AppColors.error.withValues(alpha: 0.35)
              : const Color(0xFFE0EAE7),
        ),
      ),
      child: _loadingSchedule
          ? const Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 10),
                Text(
                  'Memeriksa jadwal terpakai...',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jadwal terpakai pada ${_fmtDate(_tanggal!)}:',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                for (final slot in _scheduleSlots)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Icon(
                          slot.status == 'approved' ||
                                  slot.status == 'disetujui'
                              ? Icons.event_busy
                              : Icons.schedule,
                          size: 14,
                          color:
                              slot.status == 'approved' ||
                                      slot.status == 'disetujui'
                                  ? AppColors.error
                                  : const Color(0xFF9A6700),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${slot.startTime}–${slot.endTime} · ${slot.activityName}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildPjField() {
    if (_loadingPj) {
      return Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF7FAF9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFDCE4E2)),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text(
              'Memuat penanggung jawab...',
              style: TextStyle(fontSize: 13.5, color: AppColors.textGrey),
            ),
          ],
        ),
      );
    }

    return InkWell(
      key: const ValueKey('booking-pj'),
      borderRadius: BorderRadius.circular(14),
      onTap: _submitting ? null : _pickPenanggungJawab,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF7FAF9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFDCE4E2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.person_outline, size: 18, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _pjName.isEmpty ? 'Pilih penanggung jawab' : _pjName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  color: _pjName.isEmpty
                      ? AppColors.textGrey
                      : AppColors.textDark,
                  fontWeight: _pjName.isEmpty
                      ? FontWeight.w400
                      : FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String label, {bool required = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ),
        if (required)
          const Text(
            ' *',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.error,
            ),
          ),
      ],
    ),
  );

  InputDecoration _inputDecoration(String? hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 13.5, color: AppColors.textGrey),
    filled: true,
    fillColor: const Color(0xFFF7FAF9),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFDCE4E2)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFDCE4E2)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.error),
    ),
  );

  Widget _pickerField({
    required Key key,
    required IconData icon,
    required String hint,
    required String? value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      borderRadius: BorderRadius.circular(14),
      onTap: _submitting ? null : onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF7FAF9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFDCE4E2)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                value ?? hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  color: value == null
                      ? AppColors.textGrey
                      : AppColors.textDark,
                  fontWeight: value == null ? FontWeight.w400 : FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }
}
