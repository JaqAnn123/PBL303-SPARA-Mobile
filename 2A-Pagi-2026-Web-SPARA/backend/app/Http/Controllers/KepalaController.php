<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\{DB, Validator, Log};
use Carbon\Carbon;
use App\Models\{Peminjaman, Persetujuan, Notification, User};
use App\Exports\RekapPeminjamanExport;
use App\Services\LoanReservation;
use Barryvdh\DomPDF\Facade\Pdf;
use Maatwebsite\Excel\Facades\Excel;

class KepalaController extends Controller
{
    // ──────────────────────────────────────────────────────────────────────
    // GET /api/kepala/monitoring-peminjaman
    // ──────────────────────────────────────────────────────────────────────
    public function getMonitoringPeminjaman(Request $request)
    {
        $request->validate([
            'jenis'          => 'nullable|in:ruangan,alat,semua',
            'status'         => 'nullable|in:pending,approved,rejected,cancelled',
            'bulan'          => 'nullable|integer|min:1|max:12',
            'tahun'          => 'nullable|integer|min:2020|max:2100',
            'tanggal'        => 'nullable|date_format:Y-m-d',
            'tanggal_mulai'  => 'nullable|date_format:Y-m-d',
            'tanggal_selesai'=> 'nullable|date_format:Y-m-d|after_or_equal:tanggal_mulai',
        ]);

        $query = Peminjaman::with(['peminjam', 'alat', 'ruangan', 'persetujuans'])
            ->orderBy('activity_date', 'asc')
            ->orderBy('start_time', 'asc');

        if ($request->jenis === 'ruangan') {
            $query->whereNotNull('room_id');
        } elseif ($request->jenis === 'alat') {
            $query->whereNotNull('equipment_id');
        }

        if ($request->filled('status')) {
            $query->where('approval_status', $request->status);
        } else {
            $query->whereIn('approval_status', ['pending', 'approved']);
        }

        $this->applyDateFilter($query, $request);

        $loans = $query->get();

        $data = $loans->map(fn ($p) => [
            'loan_id'         => $p->loan_id,
            'activity_name'   => $p->activity_name,
            'activity_type'   => $p->activity_type,
            'activity_date'   => $p->activity_date?->toDateString(),
            'start_time'      => $p->start_time,
            'end_time'        => $p->end_time,
            'notes'           => $p->notes,
            'approval_status' => $p->approval_status,
            'head_reason'     => $p->head_reason,
            'created_on'      => $p->created_on?->toDateTimeString(),
            'jenis'           => $p->room_id ? 'ruangan' : 'alat',
            'name_peminjam'   => $p->peminjam?->name,
            'borrower_id'     => $p->borrower_id,
            'room_id'         => $p->room_id,
            'room_name'       => $p->ruangan?->room_name,
            'room_code'       => $p->ruangan?->room_code,
            'equipment_id'    => $p->equipment_id,
            'equipment_name'  => $p->alat?->equipment_name,
            'equipment_code'  => $p->alat?->equipment_code,
        ]);

        // Stats
        $statsQuery = Peminjaman::query();
        if ($request->jenis === 'ruangan') $statsQuery->whereNotNull('room_id');
        elseif ($request->jenis === 'alat') $statsQuery->whereNotNull('equipment_id');
        if ($request->filled('status')) $statsQuery->where('approval_status', $request->status);
        else $statsQuery->whereIn('approval_status', ['pending', 'approved']);
        $this->applyDateFilter($statsQuery, $request);
        $allActive = $statsQuery->get();

        return response()->json([
            'data'  => $data,
            'stats' => [
                'total'    => $allActive->count(),
                'pending'  => $allActive->where('approval_status', 'pending')->count(),
                'approved' => $allActive->where('approval_status', 'approved')->count(),
                'ruangan'  => $allActive->whereNotNull('room_id')->count(),
                'alat'     => $allActive->whereNotNull('equipment_id')->count(),
            ],
        ]);
    }

    // ──────────────────────────────────────────────────────────────────────
    // POST /api/kepala/batalkan-peminjaman/{id}
    // ──────────────────────────────────────────────────────────────────────
    public function batalkanPeminjaman(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'head_reason' => 'required|string|max:1000',
        ]);

        if ($validator->fails()) {
            return response()->json(['message' => 'Validation failed', 'errors' => $validator->errors()], 422);
        }

        $loan = Peminjaman::find($id);
        if (!$loan) return response()->json(['message' => 'Loan not found.'], 404);

        if (in_array($loan->approval_status, ['cancelled', 'rejected'])) {
            return response()->json(['message' => 'Loan is already cancelled or rejected.'], 422);
        }

        $loan->approval_status = 'cancelled';
        $loan->head_reason     = $request->head_reason;
        $loan->modified_on     = Carbon::now();
        $loan->save();

        Persetujuan::where('loan_id', $id)
            ->where('approval_status', 'pending')
            ->update(['approval_status' => 'rejected', 'updated_at' => Carbon::now()]);

        $itemName = $loan->ruangan?->room_name ?? $loan->alat?->equipment_name ?? 'Item';
        Notification::create([
            'id_number' => $loan->borrower_id,
            'type'      => 'cancelled',
            'title'     => 'Loan Cancelled by Head of SBUM',
            'message'   => "Loan of {$itemName} was cancelled by Head of SBUM. Reason: {$request->head_reason}.",
            'loan_id'   => $loan->loan_id,
        ]);

        return response()->json(['message' => 'Loan cancelled successfully.']);
    }

    // ──────────────────────────────────────────────────────────────────────
    // POST /api/kepala/cek-ketersediaan
    // ──────────────────────────────────────────────────────────────────────
    public function cekKetersediaan(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'jenis'         => 'required|in:ruangan,alat',
            'activity_date' => 'required|date_format:Y-m-d',
            'start_time'    => 'required|date_format:H:i',
            'end_time'      => 'required|date_format:H:i|after:start_time',
            'room_id'       => 'required_if:jenis,ruangan|integer|nullable',
            'equipment_id'  => 'required_if:jenis,alat|integer|nullable',
            'exclude_id'    => 'nullable|integer',
        ]);

        if ($validator->fails()) {
            return response()->json(['message' => 'Validation failed', 'errors' => $validator->errors()], 422);
        }

        $overlap = Peminjaman::whereNotIn('approval_status', ['cancelled', 'rejected'])
            ->whereDate('activity_date', $request->activity_date)
            ->when($request->exclude_id, fn ($q) => $q->where('loan_id', '!=', $request->exclude_id))
            ->where('start_time', '<', $request->end_time)
            ->where('end_time', '>', $request->start_time)
            ->when($request->jenis === 'ruangan', fn ($q) => $q->where('room_id', $request->room_id))
            ->when($request->jenis === 'alat',    fn ($q) => $q->where('equipment_id', $request->equipment_id))
            ->exists();

        return response()->json([
            'tersedia' => !$overlap,
            'pesan'    => $overlap ? ucfirst($request->jenis) . ' is already booked at that time.' : 'Time slot is available.',
        ]);
    }

    // ──────────────────────────────────────────────────────────────────────
    // POST /api/kepala/jadwalkan-ulang/{id}
    // ──────────────────────────────────────────────────────────────────────
    public function jadwalkanUlang(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'activity_date_new' => 'required|date_format:Y-m-d|after_or_equal:today',
            'start_time_new'    => 'required|date_format:H:i',
            'end_time_new'      => 'required|date_format:H:i|after:start_time_new',
            'room_id_new'       => 'nullable|exists:rooms,room_id',
            'head_reason'       => 'required|string|max:1000',
        ]);

        if ($validator->fails()) {
            return response()->json(['message' => 'Validation failed', 'errors' => $validator->errors()], 422);
        }

        $loan = Peminjaman::find($id);
        if (!$loan) return response()->json(['message' => 'Loan not found.'], 404);

        if (in_array($loan->approval_status, ['cancelled', 'rejected'])) {
            return response()->json(['message' => 'Loan is already cancelled or rejected.'], 422);
        }

        try {
            $reservation = new LoanReservation();
            $result = DB::transaction(function () use ($request, $id, $loan, $reservation) {
                $roomId = $request->filled('room_id_new')
                    ? (int) $request->room_id_new
                    : ($loan->room_id ? (int) $loan->room_id : null);
                $equipmentId = $loan->equipment_id ? (int) $loan->equipment_id : null;
                $resources = $reservation->lockResources($roomId, $equipmentId);

                if ($resources['room']) {
                    $conflictDate = $reservation->conflictingDate(
                        'room_id',
                        $roomId,
                        [$request->activity_date_new],
                        $request->start_time_new,
                        $request->end_time_new,
                        (int) $id,
                    );
                    if ($conflictDate) {
                        return ['conflict' => 'Room/equipment already booked at that date & time.'];
                    }
                }

                if ($resources['equipment']) {
                    $conflictDate = $reservation->conflictingDate(
                        'equipment_id',
                        $equipmentId,
                        [$request->activity_date_new],
                        $request->start_time_new,
                        $request->end_time_new,
                        (int) $id,
                    );
                    if ($conflictDate) {
                        return ['conflict' => 'Room/equipment already booked at that date & time.'];
                    }
                }

                $loan = Peminjaman::where('loan_id', $id)->lockForUpdate()->firstOrFail();
                if (in_array($loan->approval_status, ['cancelled', 'rejected'])) {
                    return ['conflict' => 'Loan is already cancelled or rejected.'];
                }

                $loan->activity_date   = $request->activity_date_new;
                $loan->start_time      = $request->start_time_new;
                $loan->end_time        = $request->end_time_new;
                $loan->approval_status = 'approved';
                $loan->head_reason     = $request->head_reason;
                $loan->modified_on     = Carbon::now();

                if ($loan->room_id && $request->filled('room_id_new')) {
                    $loan->room_id = $request->room_id_new;
                }
                $loan->save();

                $now       = Carbon::now();
                $existing  = Persetujuan::where('loan_id', $id)->get();
                if ($existing->isNotEmpty()) {
                    foreach ($existing as $ap) {
                        $ap->approval_status = 'approved';
                        $ap->updated_at      = $now;
                        $ap->save();
                    }
                } else {
                    Persetujuan::insert([
                        'loan_id'            => $id,
                        'approver_id_number' => $loan->borrower_id,
                        'approval_status'    => 'approved',
                        'created_at'         => $now,
                        'updated_at'         => $now,
                    ]);
                }

                $itemName = $loan->ruangan?->room_name ?? $loan->alat?->equipment_name ?? 'Item';
                Notification::create([
                    'id_number' => $loan->borrower_id,
                    'type'      => 'approved',
                    'title'     => 'Loan Rescheduled & Approved by Head of SBUM',
                    'message'   => "Loan of {$itemName} was rescheduled by Head of SBUM and approved directly.",
                    'loan_id'   => $loan->loan_id,
                ]);

                return ['loan' => $loan];
            }, 3);

            if (isset($result['conflict'])) {
                $status = str_starts_with($result['conflict'], 'Loan is already') ? 422 : 409;
                return response()->json(['message' => $result['conflict']], $status);
            }

            return response()->json(['message' => 'Loan rescheduled and approved by Head of SBUM.', 'data' => $result['loan']->fresh()]);

        } catch (\Throwable $e) {
            Log::error('Reschedule failed: ' . $e->getMessage());
            return response()->json(['message' => 'An error occurred.', 'error' => $e->getMessage()], 500);
        }
    }

    // ──────────────────────────────────────────────────────────────────────
    // Export
    // ──────────────────────────────────────────────────────────────────────
    public function exportPdf(Request $request)
    {
        $loans   = $this->buildRekapQuery($request)->get();
        $data    = $this->mapRekapData($loans);
        $periode = $this->periodeLabel($request);

        $pdf = Pdf::loadView('pdf.rekap-peminjaman', ['data' => $data, 'periode' => $periode])
            ->setPaper('a4', 'landscape');
        return $pdf->download('rekap-peminjaman-' . str($periode)->slug('-') . '.pdf');
    }

    public function exportExcel(Request $request)
    {
        $loans   = $this->buildRekapQuery($request)->get();
        $data    = $this->mapRekapData($loans);
        $periode = $this->periodeLabel($request);
        return Excel::download(new RekapPeminjamanExport($data), 'rekap-peminjaman-' . str($periode)->slug('-') . '.xlsx');
    }

    // ──────────────────────────────────────────────────────────────────────
    // Private helpers
    // ──────────────────────────────────────────────────────────────────────
    private function applyDateFilter($query, Request $request): void
    {
        if ($request->filled('tanggal')) {
            $query->whereDate('activity_date', $request->tanggal);
            return;
        }
        if ($request->filled('tanggal_mulai') || $request->filled('tanggal_selesai')) {
            if ($request->filled('tanggal_mulai')) $query->whereDate('activity_date', '>=', $request->tanggal_mulai);
            if ($request->filled('tanggal_selesai')) $query->whereDate('activity_date', '<=', $request->tanggal_selesai);
            return;
        }
        if ($request->filled('bulan') || $request->filled('tahun')) {
            $bulan = (int) $request->input('bulan', now()->month);
            $tahun = (int) $request->input('tahun', now()->year);
            $query->whereYear('activity_date', $tahun)->whereMonth('activity_date', $bulan);
        }
    }

    private function periodeLabel(Request $request): string
    {
        if ($request->filled('tanggal')) return Carbon::parse($request->tanggal)->translatedFormat('d F Y');
        if ($request->filled('tanggal_mulai') || $request->filled('tanggal_selesai')) {
            $mulai   = $request->filled('tanggal_mulai') ? Carbon::parse($request->tanggal_mulai)->translatedFormat('d F Y') : 'Start';
            $selesai = $request->filled('tanggal_selesai') ? Carbon::parse($request->tanggal_selesai)->translatedFormat('d F Y') : 'End';
            return "{$mulai} - {$selesai}";
        }
        $bulan = (int) $request->input('bulan', now()->month);
        $tahun = (int) $request->input('tahun', now()->year);
        return Carbon::create()->month($bulan)->translatedFormat('F') . " {$tahun}";
    }

    private function buildRekapQuery(Request $request)
    {
        $request->validate([
            'jenis'           => 'nullable|in:ruangan,alat,semua',
            'status'          => 'nullable|in:pending,approved,rejected,cancelled',
            'activity_type'   => 'nullable|in:academic,non-academic',
            'bulan'           => 'nullable|integer|min:1|max:12',
            'tahun'           => 'nullable|integer|min:2020|max:2100',
            'tanggal'         => 'nullable|date_format:Y-m-d',
            'tanggal_mulai'   => 'nullable|date_format:Y-m-d',
            'tanggal_selesai' => 'nullable|date_format:Y-m-d|after_or_equal:tanggal_mulai',
        ]);

        $query = Peminjaman::with(['peminjam', 'alat', 'ruangan']);
        $this->applyDateFilter($query, $request);

        if ($request->filled('jenis') && $request->jenis !== 'semua') {
            $request->jenis === 'ruangan' ? $query->whereNotNull('room_id') : $query->whereNotNull('equipment_id');
        }
        if ($request->filled('status'))        $query->where('approval_status', $request->status);
        if ($request->filled('activity_type')) $query->where('activity_type', $request->activity_type);

        return $query->orderBy('activity_date')->orderBy('start_time');
    }

    private function mapRekapData($loans)
    {
        return $loans->map(fn ($p) => [
            'loan_id'         => $p->loan_id,
            'activity_name'   => $p->activity_name,
            'activity_type'   => $p->activity_type,
            'activity_date'   => $p->activity_date?->toDateString(),
            'start_time'      => $p->start_time,
            'end_time'        => $p->end_time,
            'notes'           => $p->notes,
            'approval_status' => $p->approval_status,
            'jenis'           => $p->room_id ? 'ruangan' : 'alat',
            'name_peminjam'   => $p->peminjam?->name,
            'room_name'       => $p->ruangan?->room_name,
            'room_code'       => $p->ruangan?->room_code,
            'equipment_name'  => $p->alat?->equipment_name,
            'equipment_code'  => $p->alat?->equipment_code,
        ]);
    }
}
