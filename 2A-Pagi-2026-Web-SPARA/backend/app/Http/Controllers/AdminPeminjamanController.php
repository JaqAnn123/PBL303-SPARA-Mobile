<?php

namespace App\Http\Controllers;

use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use App\Models\{Peminjaman, Persetujuan};
use App\Http\Resources\PeminjamanResource;
use App\Services\LoanMailService;

class AdminPeminjamanController extends Controller
{
    private function normalizeBookingRequest(Request $request): void
    {
        $map = [
            'nama_kegiatan'   => 'activity_name',
            'name_kegiatan'   => 'activity_name',
            'jenis_kegiatan'  => 'activity_type',
            'hari_tanggal'    => 'activity_date',
            'tanggal_mulai'   => 'start_date',
            'tanggal_selesai' => 'end_date',
            'jam_mulai'       => 'start_time',
            'jam_selesai'     => 'end_time',
            'keterangan'      => 'notes',
            'id_alat'         => 'equipment_id',
            'id_ruangan'      => 'room_id',
        ];

        $merged = [];
        foreach ($map as $legacy => $canonical) {
            if (!$request->has($canonical) && $request->has($legacy)) {
                $merged[$canonical] = $request->input($legacy);
            }
        }

        $rawType = $merged['activity_type'] ?? $request->input('activity_type');
        if (is_string($rawType)) {
            $normalizedType = match (strtolower(trim($rawType))) {
                'akademik'     => 'academic',
                'non-akademik' => 'non-academic',
                default        => strtolower(trim($rawType)),
            };
            $merged['activity_type'] = $normalizedType;
        }

        if ($merged !== []) {
            $request->merge($merged);
        }
    }

    /**
     * POST /api/booking-admin
     *
     * Admin membuat peminjaman yang langsung berstatus "approved"
     * tanpa melalui alur persetujuan bertahap.
     * Hanya bisa diakses oleh role admin.
     */
    public function store(Request $request)
    {
        if (!$request->user()?->isAdmin()) {
            return response()->json(['message' => 'Hanya admin yang dapat menggunakan fitur ini.'], 403);
        }

        $this->normalizeBookingRequest($request);

        $validator = Validator::make($request->all(), [
            'activity_name' => 'required|string|max:255',
            'activity_type' => 'required|in:academic,non-academic',
            'activity_date' => 'required|date',
            'start_date'    => 'nullable|date',
            'end_date'      => 'nullable|date|after_or_equal:start_date',
            'start_time'    => 'required|date_format:H:i',
            'end_time'      => 'required|date_format:H:i',
            'notes'         => 'nullable|string',
            'equipment_id'  => 'nullable|exists:equipment,equipment_id',
            'room_id'       => 'nullable|exists:rooms,room_id',
        ]);

        if ($validator->fails()) {
            return response()->json(['message' => 'Validation failed', 'errors' => $validator->errors()], 422);
        }

        if (!$request->filled('equipment_id') && !$request->filled('room_id')) {
            return response()->json(['message' => 'Pilih ruangan atau alat yang akan dipinjam.'], 422);
        }

        $startDate = $request->start_date ?? $request->activity_date;
        $endDate   = $request->end_date   ?? $request->activity_date;

        if ($startDate === $endDate && $request->end_time <= $request->start_time) {
            return response()->json([
                'message' => 'Jam selesai harus setelah jam mulai untuk peminjaman di hari yang sama.',
                'errors' => [
                    'end_time' => ['Jam selesai harus setelah jam mulai untuk peminjaman di hari yang sama.'],
                ],
            ], 422);
        }

        $allDates = [];
        $cur = Carbon::parse($startDate);
        $end = Carbon::parse($endDate);
        while ($cur->lte($end)) {
            $allDates[] = $cur->toDateString();
            $cur->addDay();
        }
        if (count($allDates) > 30) {
            return response()->json(['message' => 'Maximum loan period is 30 days.'], 422);
        }

        if ($request->filled('room_id')) {
            foreach ($allDates as $tgl) {
                $konflik = Peminjaman::where('room_id', $request->room_id)
                    ->whereNotIn('approval_status', ['rejected', 'cancelled'])
                    ->where(function ($q) use ($tgl) {
                        $q->whereDate('activity_date', $tgl)
                          ->orWhere(function ($q2) use ($tgl) {
                              $q2->whereDate('start_date', '<=', $tgl)
                                 ->whereDate('end_date', '>=', $tgl);
                          });
                    })
                    ->where(function ($q) use ($request) {
                        $q->where('start_time', '<', $request->end_time)
                          ->where('end_time', '>', $request->start_time);
                    })
                    ->where(fn ($q) => $q->where('start_time', '<', $request->end_time)->where('end_time', '>', $request->start_time))
                    ->exists();

                if ($konflik) {
                    return response()->json([
                        'message' => "Ruangan sudah dibooking pada tanggal {$tgl} jam {$request->start_time}–{$request->end_time}.",
                    ], 409);
                }
            }
        }

        if ($request->filled('equipment_id')) {
            foreach ($allDates as $tgl) {
                $konflik = Peminjaman::where('equipment_id', $request->equipment_id)
                    ->whereNotIn('approval_status', ['rejected', 'cancelled'])
                    ->where(function ($q) use ($tgl) {
                        $q->whereDate('activity_date', $tgl)
                          ->orWhere(function ($q2) use ($tgl) {
                              $q2->whereDate('start_date', '<=', $tgl)
                                 ->whereDate('end_date', '>=', $tgl);
                          });
                    })
                    ->where(function ($q) use ($request) {
                        $q->where('start_time', '<', $request->end_time)
                          ->where('end_time', '>', $request->start_time);
                    })
                    ->where(fn ($q) => $q->where('start_time', '<', $request->end_time)->where('end_time', '>', $request->start_time))
                    ->exists();

                if ($konflik) {
                    return response()->json([
                        'message' => "Alat sudah dipinjam pada tanggal {$tgl} jam {$request->start_time}–{$request->end_time}.",
                    ], 409);
                }
            }
        }

        $peminjaman = DB::transaction(function () use ($request, $startDate, $endDate) {
            $now = Carbon::now();

            $loan = Peminjaman::create([
                'activity_name'   => $request->activity_name,
                'activity_type'   => $request->activity_type,
                'activity_date'   => $startDate,
                'start_date'      => $startDate,
                'end_date'        => $endDate,
                'start_time'      => $request->start_time,
                'end_time'        => $request->end_time,
                'notes'           => $request->notes,
                'approval_status' => 'approved',
                'borrower_id'     => $request->user()->id_number,
                'equipment_id'    => $request->equipment_id,
                'room_id'         => $request->room_id,
                'created_on'      => $now,
                'modified_on'     => $now,
            ]);

            Persetujuan::create([
                'loan_id'            => $loan->loan_id,
                'approver_id_number' => $request->user()->id_number,
                'approval_status'    => 'approved',
                'created_at'         => $now,
                'updated_at'         => $now,
            ]);

            return $loan;
        });

        $loan->load(['ruangan', 'alat', 'peminjam', 'persetujuans']);
        app(LoanMailService::class)->sendApproved($loan);

        return response()->json([
            'message'    => 'Loan created and approved directly by admin.',
            'peminjaman' => new PeminjamanResource($loan),
        ], 201);
    }

    /**
     * GET /api/booking-admin
     * Semua peminjaman milik admin yang sedang login.
     */
    public function index(Request $request)
    {
        if (!$request->user()?->isAdmin()) {
            return response()->json(['message' => 'Akses ditolak.'], 403);
        }

        $riwayat = Peminjaman::with(['persetujuans', 'ruangan', 'alat', 'peminjam'])
            ->where('borrower_id', $request->user()->id_number)
            ->orderBy('created_on', 'desc')
            ->get();

        return response()->json([
            'message' => 'Admin loan data retrieved.',
            'data'    => PeminjamanResource::collection($loans),
        ]);
    }
}
