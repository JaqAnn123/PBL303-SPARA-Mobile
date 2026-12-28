<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\{DB, Validator, Mail, Log};
use Illuminate\Validation\Rule;
use Carbon\Carbon;
use App\Models\{Peminjaman, Persetujuan, Notification, User, Alat, Ruangan};
use App\Http\Resources\{PeminjamanResource, PersetujuanResource, ListPersetujuanResource};
use App\Mail\{ApprovalRequestMail, PersetujuanDitolakMail};
use App\Http\Controllers\ApprovalTokenController;
use App\Services\LoanReservation;
use App\Services\LoanMailService;

class PeminjamanController extends Controller
{
    private function normalizeLoanRequest(Request $request): void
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

    // ────────────────────────────────────────────────────────────────────────
    // CREATE
    // ────────────────────────────────────────────────────────────────────────
    public function create(Request $request)
    {
        $this->normalizeLoanRequest($request);

        $validator = Validator::make($request->all(), [
            'activity_name'              => 'required|string|max:255',
            'activity_type'              => 'required|in:academic,non-academic',
            'activity_date'              => 'required|date|after_or_equal:today',
            'start_date'                 => 'nullable|date|after_or_equal:today',
            'end_date'                   => 'nullable|date|after_or_equal:start_date',
            'start_time'                 => 'required|date_format:H:i',
            'end_time'                   => 'required|date_format:H:i',
            'notes'                      => 'nullable|string',
            'equipment_id'               => 'nullable|required_without:room_id|exists:equipment,equipment_id',
            'room_id'                    => 'nullable|required_without:equipment_id|exists:rooms,room_id',
            'id_number_penanggungjawab'  => [
                'required',
                Rule::exists('users', 'id_number')->whereIn('role', ['lecturer', 'pic']),
            ],
        ]);

        if ($validator->fails()) {
            return response()->json(['message' => 'Validation failed', 'errors' => $validator->errors()], 422);
        }

        $startDate = $request->start_date ?? $request->activity_date;
        $endDate   = $request->end_date   ?? $request->activity_date;

        if ($endDate < $startDate) {
            return response()->json(['message' => 'end_date cannot be before start_date.'], 422);
        }

        if ($startDate === $endDate && $request->end_time <= $request->start_time) {
            return response()->json([
                'message' => 'Jam selesai harus setelah jam mulai untuk peminjaman di hari yang sama.',
                'errors' => [
                    'end_time' => ['Jam selesai harus setelah jam mulai untuk peminjaman di hari yang sama.'],
                ],
            ], 422);
        }

        // Build date range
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

        $reservation = new LoanReservation();
        $result = DB::transaction(function () use ($request, $reservation, $allDates, $startDate, $endDate) {
            $resources = $reservation->lockResources(
                $request->filled('room_id') ? (int) $request->room_id : null,
                $request->filled('equipment_id') ? (int) $request->equipment_id : null,
            );

            if ($resources['room'] && $resources['room']->room_status !== 'available') {
                return ['unavailable' => 'Room is currently unavailable for booking.'];
            }

            if ($resources['equipment'] && $resources['equipment']->equipment_status !== 'available') {
                return ['unavailable' => 'Equipment is currently unavailable for booking.'];
            }

            if ($resources['room']) {
                $conflictDate = $reservation->conflictingDate(
                    'room_id',
                    (int) $request->room_id,
                    $allDates,
                    $request->start_time,
                    $request->end_time,
                );

                if ($conflictDate) {
                    return ['conflict' => "Room already booked on {$conflictDate} {$request->start_time}–{$request->end_time}."];
                }
            }

            if ($resources['equipment']) {
                $conflictDate = $reservation->conflictingDate(
                    'equipment_id',
                    (int) $request->equipment_id,
                    $allDates,
                    $request->start_time,
                    $request->end_time,
                );

                if ($conflictDate) {
                    return ['conflict' => "Equipment already borrowed on {$conflictDate} {$request->start_time}–{$request->end_time}."];
                }
            }

            $loan = Peminjaman::create([
                'activity_name'   => $request->activity_name,
                'activity_type'   => $request->activity_type,
                'activity_date'   => $startDate,
                'start_date'      => $startDate,
                'end_date'        => $endDate,
                'start_time'      => $request->start_time,
                'end_time'        => $request->end_time,
                'notes'           => $request->notes,
                'approval_status' => 'pending',
                'borrower_id'     => $request->user()->id_number,
                'equipment_id'    => $request->equipment_id,
                'room_id'         => $request->room_id,
                'created_on'      => Carbon::now(),
                'modified_on'     => null,
            ]);

            $pjId = (string) $request->id_number_penanggungjawab;
            $picIds = collect([
                $resources['room']?->pic_id_number,
                $resources['equipment']?->pic_id_number,
            ])
                ->filter(fn ($id) => $id !== null && (string) $id !== $pjId)
                ->map(fn ($id) => (int) $id)
                ->unique()
                ->values();

            $approvals = [
                ['loan_id' => $loan->loan_id, 'approver_id_number' => $request->id_number_penanggungjawab, 'approval_status' => 'pending', 'created_at' => now(), 'updated_at' => now()],
            ];
            foreach ($picIds as $picIdNumber) {
                $approvals[] = ['loan_id' => $loan->loan_id, 'approver_id_number' => $picIdNumber, 'approval_status' => 'pending', 'created_at' => now(), 'updated_at' => now()];
            }
            $approvals[] = ['loan_id' => $loan->loan_id, 'approver_id_number' => null, 'approval_status' => 'pending', 'created_at' => now(), 'updated_at' => now()];

            Persetujuan::insert($approvals);

            $firstApproval = Persetujuan::where('loan_id', $loan->loan_id)->orderBy('id')->first();
            $token = ApprovalTokenController::generateToken($firstApproval);
            $loan->load(['ruangan.picUser', 'alat.picUser', 'peminjam', 'persetujuans.user']);
            $itemName = $loan->ruangan?->room_name ?? $loan->alat?->equipment_name ?? 'Item';

            Notification::create([
                'id_number' => $request->id_number_penanggungjawab,
                'type'      => 'pending',
                'title'     => 'New Loan Request',
                'message'   => "{$itemName} submitted by {$request->user()->name}, needs your approval.",
                'loan_id'   => $loan->loan_id,
            ]);

            return ['loan' => $loan, 'token' => $token, 'item_name' => $itemName];
        }, 3);

        if (isset($result['unavailable'])) {
            return response()->json(['message' => $result['unavailable']], 422);
        }

        if (isset($result['conflict'])) {
            return response()->json(['message' => $result['conflict']], 409);
        }

        $loan = $result['loan'];
        $token = $result['token'];
        $itemName = $result['item_name'];

        // Email to PJ
        $pj = User::where('id_number', $request->id_number_penanggungjawab)->first();
        if ($pj?->email) {
            try {
                Mail::to($pj->email)->send(new ApprovalRequestMail(
                    namaApprover:  $pj->name,
                    namaPeminjam:  $request->user()->name,
                    itemName:      $itemName,
                    namaKegiatan:  $loan->activity_name,
                    tanggal:       Carbon::parse($loan->activity_date)->translatedFormat('l, d F Y'),
                    jamMulai:      $loan->start_time,
                    jamSelesai:    $loan->end_time,
                    peran:         'Responsible Party',
                    linkSetujui:   url("/api/approve/{$token}"),
                    linkTolak:     url("/api/tolak/{$token}"),
                ));
            } catch (\Throwable $e) {
                Log::warning('Failed to send approval email to PJ', ['to' => $pj->email, 'error' => $e->getMessage()]);
            }
        }

        return response()->json([
            'message'    => 'Loan submitted successfully.',
            'peminjaman' => new PeminjamanResource($loan),
            'approvals'  => PersetujuanResource::collection($loan->persetujuans),
        ], 201);
    }

    // ────────────────────────────────────────────────────────────────────────
    // READ
    // ────────────────────────────────────────────────────────────────────────
    public function getPenanggungJawab()
    {
        $list = DB::table('users')->whereIn('role', ['lecturer', 'pic'])->select('id_number', 'name')->get();
        return response()->json(['penanggung_jawab' => $list]);
    }

    public function getPeminjaman()
    {
        $loans = Peminjaman::where('borrower_id', request()->user()->id_number)->latest()->take(5)->get();
        return response()->json(['peminjaman' => PeminjamanResource::collection($loans)]);
    }

    public function getAllPeminjaman()
    {
        $loans = Peminjaman::with(['persetujuans', 'ruangan', 'alat', 'peminjam'])
            ->where('borrower_id', request()->user()->id_number)
            ->orderBy('created_on', 'desc')
            ->get();

        return response()->json(['message' => 'Loan history retrieved.', 'data' => PeminjamanResource::collection($loans)]);
    }

    public function riwayat()
    {
        $loans = Peminjaman::with(['persetujuans', 'ruangan', 'alat', 'peminjam'])
            ->where('borrower_id', request()->user()->id_number)
            ->orderBy('created_on', 'desc')
            ->get();

        return response()->json(['message' => 'Loan history retrieved.', 'data' => PeminjamanResource::collection($loans)]);
    }

    public function riwayatDebug(Request $request)
    {
        if (!app()->environment('local')) {
            return response()->json(['message' => 'Debug route only available in local environment.'], 403);
        }
        $nomor = $request->query('nomor');
        if (!$nomor) {
            return response()->json(['message' => 'Parameter nomor is required.'], 400);
        }
        $loans = Peminjaman::with(['persetujuans', 'ruangan', 'alat', 'peminjam'])
            ->where('borrower_id', $nomor)
            ->orderBy('created_on', 'desc')
            ->get();

        return response()->json(['message' => 'Debug loan history.', 'data' => PeminjamanResource::collection($loans)]);
    }

    public function dashboard()
    {
        $totalAlat    = Alat::count();
        $totalRuangan = Ruangan::count();
        $alatDipinjam = Peminjaman::whereNotNull('equipment_id')
            ->whereIn('approval_status', ['pending', 'approved'])
            ->distinct('equipment_id')->count('equipment_id');
        $ruanganDipinjam = Peminjaman::whereNotNull('room_id')
            ->whereIn('approval_status', ['pending', 'approved'])
            ->distinct('room_id')->count('room_id');

        $user = request()->user();
        if (in_array($user->role, ['lecturer', 'pic'])) {
            $perluDisetujui = Persetujuan::where('approver_id_number', $user->id_number)
                ->where('approval_status', 'pending')->count();
        } elseif ($user->role === 'admin') {
            $perluDisetujui = Persetujuan::whereNull('approver_id_number')
                ->where('approval_status', 'pending')
                ->whereRaw("NOT EXISTS (SELECT 1 FROM approvals AS earlier WHERE earlier.loan_id = approvals.loan_id AND earlier.id < approvals.id AND earlier.approval_status != 'approved')")
                ->count();
        } else {
            $perluDisetujui = Peminjaman::where('borrower_id', $user->id_number)
                ->where('approval_status', 'pending')->count();
        }

        return response()->json([
            'total_alat'       => $totalAlat,
            'total_ruangan'    => $totalRuangan,
            'alat_dipinjam'    => $alatDipinjam,
            'ruangan_dipinjam' => $ruanganDipinjam,
            'perlu_disetujui'  => $perluDisetujui,
        ]);
    }

    public function getPersetujuan()
    {
        $approvals = Persetujuan::where(function ($q) {
                $q->where('approver_id_number', request()->user()->id_number);
                if (request()->user()->role === 'admin') {
                    $q->orWhereNull('approver_id_number');
                }
            })
            ->whereRaw("NOT EXISTS (SELECT 1 FROM approvals AS earlier WHERE earlier.loan_id = approvals.loan_id AND earlier.id < approvals.id AND earlier.approval_status != 'approved')")
            ->latest()->take(5)->get();

        return response()->json(['persetujuan' => $approvals]);
    }

    public function getPersetujuanList()
    {
        $list = Persetujuan::with([
                'loan.peminjam',
                'loan.ruangan.picUser',
                'loan.alat.picUser',
                'user',
            ])
            ->where(function ($q) {
                $q->where('approver_id_number', request()->user()->id_number);
                if (request()->user()->role === 'admin') {
                    $q->orWhereNull('approver_id_number');
                }
            })
            ->whereRaw("NOT EXISTS (SELECT 1 FROM approvals AS earlier WHERE earlier.loan_id = approvals.loan_id AND earlier.id < approvals.id AND earlier.approval_status != 'approved')")
            ->latest()->get();

        return response()->json(['persetujuan_list' => ListPersetujuanResource::collection($list)]);
    }

    public function getKalender(Request $request)
    {
        $request->validate([
            'bulan'  => 'nullable|integer|min:1|max:12',
            'tahun'  => 'nullable|integer|min:2020|max:2100',
            'jenis'  => 'nullable|in:ruangan,alat,semua',
            'status' => 'nullable|in:pending,approved,rejected',
        ]);

        $bulan = (int) $request->input('bulan', now()->month);
        $tahun = (int) $request->input('tahun', now()->year);

        $query = Peminjaman::with(['ruangan', 'alat'])
            ->whereYear('activity_date', $tahun)
            ->whereMonth('activity_date', $bulan)
            ->whereNotIn('approval_status', ['cancelled']);

        if ($request->filled('jenis') && $request->jenis !== 'semua') {
            $request->jenis === 'ruangan'
                ? $query->whereNotNull('room_id')
                : $query->whereNotNull('equipment_id');
        }
        if ($request->filled('status')) {
            $query->where('approval_status', $request->status);
        }

        $data = $query->orderBy('activity_date')->orderBy('start_time')
            ->get()
            ->map(fn ($p) => [
                'loan_id'         => $p->loan_id,
                'activity_date'   => $p->activity_date?->toDateString(),
                'start_time'      => substr($p->start_time, 0, 5),
                'end_time'        => substr($p->end_time,   0, 5),
                'item'            => $p->ruangan?->room_name ?? $p->alat?->equipment_name ?? '-',
                'jenis'           => $p->room_id ? 'ruangan' : 'alat',
                'approval_status' => $p->approval_status,
            ]);

        return response()->json(['data' => $data]);
    }

    public function getPeminjamanRekapitulasi(Request $request)
    {
        $request->validate([
            'filter'   => 'nullable|in:seminggu,sebulan',
            'tanggal'  => 'nullable|date_format:Y-m-d',
            'dari'     => 'nullable|date_format:Y-m-d|required_with:sampai',
            'sampai'   => 'nullable|date_format:Y-m-d|required_with:dari|after_or_equal:dari',
            'status'   => 'nullable|in:pending,approved,rejected',
            'per_page' => 'nullable|integer|min:1|max:100',
        ]);

        $query = Peminjaman::with(['peminjam', 'alat', 'ruangan'])
            ->orderBy('activity_date', 'desc')
            ->orderBy('start_time', 'asc');

        $acuan = $request->filled('tanggal') ? Carbon::parse($request->tanggal) : Carbon::today();

        if ($request->filled('filter')) {
            match ($request->filter) {
                'seminggu' => $query->whereBetween('activity_date', [
                    $acuan->copy()->startOfWeek(Carbon::MONDAY)->toDateString(),
                    $acuan->copy()->endOfWeek(Carbon::SUNDAY)->toDateString(),
                ]),
                'sebulan'  => $query->whereBetween('activity_date', [
                    $acuan->copy()->startOfMonth()->toDateString(),
                    $acuan->copy()->endOfMonth()->toDateString(),
                ]),
            };
        } elseif ($request->filled('dari') && $request->filled('sampai')) {
            $query->whereBetween('activity_date', [$request->dari, $request->sampai]);
        } elseif ($request->filled('tanggal')) {
            $query->whereDate('activity_date', $request->tanggal);
        }

        if ($request->filled('status')) {
            $query->where('approval_status', $request->status);
        }

        $statusCounts = (clone $query)
            ->reorder()
            ->select('approval_status')
            ->selectRaw('COUNT(*) as total')
            ->groupBy('approval_status')
            ->pluck('total', 'approval_status')
            ->map(fn ($total) => (int) $total)
            ->all();

        $dailyCounts = (clone $query)
            ->reorder()
            ->select('activity_date', 'approval_status')
            ->selectRaw('COUNT(*) as total')
            ->groupBy('activity_date', 'approval_status')
            ->orderBy('activity_date')
            ->get()
            ->map(fn ($row) => [
                'activity_date' => $row->activity_date?->toDateString(),
                'approval_status' => $row->approval_status,
                'total' => (int) $row->total,
            ]);

        $perPage = min((int) $request->input('per_page', 15), 100);
        $data    = $query->paginate($perPage);

        return response()->json([
            'success' => true,
            'meta' => $this->buildMeta($request, $acuan),
            'summary' => [
                'total' => $data->total(),
                'by_status' => $statusCounts,
                'by_date' => $dailyCounts,
            ],
            'data' => $data,
        ]);
    }

    private function buildMeta(Request $request, Carbon $acuan): array
    {
        $meta = ['filter_aktif' => $request->input('filter', 'custom')];
        if ($request->filled('filter')) {
            $meta += match ($request->filter) {
                'seminggu' => ['dari' => $acuan->copy()->startOfWeek(Carbon::MONDAY)->toDateString(), 'sampai' => $acuan->copy()->endOfWeek(Carbon::SUNDAY)->toDateString()],
                'sebulan'  => ['dari' => $acuan->copy()->startOfMonth()->toDateString(),               'sampai' => $acuan->copy()->endOfMonth()->toDateString()],
            };
        } elseif ($request->filled('dari')) {
            $meta += ['dari' => $request->dari, 'sampai' => $request->sampai];
        } elseif ($request->filled('tanggal')) {
            $meta += ['tanggal' => $request->tanggal];
        }
        return $meta;
    }

    // ────────────────────────────────────────────────────────────────────────
    // APPROVE / REJECT / CANCEL
    // ────────────────────────────────────────────────────────────────────────
    public function setujuPeminjaman($id)
    {
        $user = request()->user();
        $approval = Persetujuan::find($id);
        if (!$approval) return response()->json(['message' => 'Approval not found.'], 404);

        if ($approval->approver_id_number === null) {
            if (!$user->isAdmin()) {
                return response()->json(['message' => 'Only Admin can approve this step.'], 403);
            }
        } elseif ((string) $approval->approver_id_number !== (string) $user->id_number) {
            return response()->json(['message' => 'You are not authorized to approve this request.'], 403);
        }

        $loan = Peminjaman::with(['persetujuans', 'ruangan', 'alat', 'peminjam'])->find($approval->loan_id);
        if (!$loan) return response()->json(['message' => 'Loan not found.'], 404);

        if ($loan->approval_status === 'cancelled') return response()->json(['message' => 'Loan already cancelled.'], 422);
        if ($loan->approval_status === 'rejected') return response()->json(['message' => 'Loan already rejected.'], 422);
        if ($loan->approval_status === 'approved') return response()->json(['message' => 'Loan already approved.'], 422);
        if ($approval->approval_status !== 'pending') return response()->json(['message' => 'Approval step already processed.'], 422);

        $allApprovals  = $loan->persetujuans->sortBy('id')->values();
        $currentIndex  = $allApprovals->search(fn ($item) => (int) $item->id === (int) $id);
        if ($currentIndex === false) return response()->json(['message' => 'Invalid data.'], 422);

        for ($i = 0; $i < $currentIndex; $i++) {
            if ($allApprovals[$i]->approval_status !== 'approved') {
                return response()->json(['message' => 'Previous approval step not yet approved.'], 422);
            }
        }

        $approval->approval_status  = 'approved';
        $approval->approval_token   = null;
        $approval->token_expires_at = null;
        $approval->updated_at       = Carbon::now();
        $approval->save();

        $itemName     = $loan->ruangan?->room_name ?? $loan->alat?->equipment_name ?? 'Item';
        $approverName = optional($approval->user)->name ?? auth()->user()?->name ?? 'System';
        $frontendUrl  = rtrim(env('FRONTEND_URL', env('APP_URL')), '/');
        $dateFormatted = Carbon::parse($loan->activity_date)->translatedFormat('l, d F Y');

        $allApproved = Persetujuan::where('loan_id', $loan->loan_id)
            ->where('approval_status', '!=', 'approved')->doesntExist();

        if ($allApproved) {
            $loan->approval_status = 'approved';
            $loan->save();

            Notification::create([
                'id_number' => $loan->borrower_id,
                'type'      => 'approved',
                'title'     => 'Loan Approved ✅',
                'message'   => "Loan of {$itemName} has been approved by all parties and is ready to use.",
                'loan_id'   => $loan->loan_id,
            ]);

            app(LoanMailService::class)->sendApproved($loan);
        } else {
            Notification::create([
                'id_number' => $loan->borrower_id,
                'type'      => 'progress',
                'title'     => 'Approval in Progress',
                'message'   => "{$itemName} approved by {$approverName}. Waiting for next approval step.",
                'loan_id'   => $loan->loan_id,
            ]);

            $next = Persetujuan::where('loan_id', $loan->loan_id)->where('id', '>', $approval->id)->orderBy('id')->first();
            if ($next) {
                $nextToken = ApprovalTokenController::generateToken($next);
                if ($next->approver_id_number) {
                    $nextUser = User::where('id_number', $next->approver_id_number)->first();
                    Notification::create([
                        'id_number' => $next->approver_id_number,
                        'type'      => 'pending',
                        'title'     => 'Approval Required',
                        'message'   => "{$itemName} approved by {$approverName}, needs your approval.",
                        'loan_id'   => $loan->loan_id,
                    ]);
                    if ($nextUser?->email) {
                        try {
                            Mail::to($nextUser->email)->send(new ApprovalRequestMail(
                                namaApprover: $nextUser->name,
                                namaPeminjam: $loan->peminjam?->name ?? 'Borrower',
                                itemName:     $itemName,
                                namaKegiatan: $loan->activity_name,
                                tanggal:      $dateFormatted,
                                jamMulai:     $loan->start_time,
                                jamSelesai:   $loan->end_time,
                                peran:        match ($nextUser->role) { 'pic' => 'PIC', 'admin' => 'Admin', default => ucfirst($nextUser->role) },
                                linkSetujui:  url("/api/approve/{$nextToken}"),
                                linkTolak:    url("/api/tolak/{$nextToken}"),
                            ));
                        } catch (\Throwable $e) {
                            Log::warning('Failed to send approval email', ['to' => $nextUser->email, 'error' => $e->getMessage()]);
                        }
                    }
                } else {
                    foreach (User::where('role', 'admin')->get() as $admin) {
                        Notification::create([
                            'id_number' => $admin->id_number,
                            'type'      => 'pending',
                            'title'     => 'Admin Approval Required',
                            'message'   => "{$itemName} approved by {$approverName}, waiting for Admin approval.",
                            'loan_id'   => $loan->loan_id,
                        ]);
                        if ($admin->email) {
                            try {
                                Mail::to($admin->email)->send(new ApprovalRequestMail(
                                    namaApprover: $admin->name,
                                    namaPeminjam: $loan->peminjam?->name ?? 'Borrower',
                                    itemName:     $itemName,
                                    namaKegiatan: $loan->activity_name,
                                    tanggal:      $dateFormatted,
                                    jamMulai:     $loan->start_time,
                                    jamSelesai:   $loan->end_time,
                                    peran:        'Admin',
                                    linkSetujui:  url("/api/approve/{$nextToken}"),
                                    linkTolak:    url("/api/tolak/{$nextToken}"),
                                ));
                            } catch (\Throwable $e) {
                                Log::warning('Failed to send approval email to admin', ['to' => $admin->email, 'error' => $e->getMessage()]);
                            }
                        }
                    }
                }
            }
        }

        return response()->json(['message' => 'Loan approved.', 'persetujuan' => new PersetujuanResource($approval)]);
    }

    public function tolakPeminjaman($id)
    {
        $user = request()->user();
        $approval = Persetujuan::find($id);
        if (!$approval) return response()->json(['message' => 'Approval not found.'], 404);

        if ($approval->approver_id_number === null) {
            if (!$user->isAdmin()) {
                return response()->json(['message' => 'Only Admin can reject this step.'], 403);
            }
        } elseif ((string) $approval->approver_id_number !== (string) $user->id_number) {
            return response()->json(['message' => 'You are not authorized to reject this request.'], 403);
        }

        $loan = Peminjaman::find($approval->loan_id);
        if (!$loan) return response()->json(['message' => 'Loan not found.'], 404);

        if ($loan->approval_status !== 'pending') {
            return response()->json(['message' => 'Only pending loans can be rejected.'], 422);
        }
        if ($approval->approval_status !== 'pending') {
            return response()->json(['message' => 'Approval step already processed.'], 422);
        }

        $itemName = $loan->ruangan?->room_name ?? $loan->alat?->equipment_name ?? 'Item';
        $rejector = $user->name ?? 'System';

        DB::beginTransaction();
        try {
            $approval->approval_status  = 'rejected';
            $approval->approval_token   = null;
            $approval->token_expires_at = null;
            $approval->updated_at       = Carbon::now();
            $approval->save();

            if ($loan->approval_status !== 'rejected') {
                $loan->approval_status = 'rejected';
                $loan->save();
            }

            Notification::create([
                'id_number' => $loan->borrower_id,
                'type'      => 'rejected',
                'title'     => 'Loan Rejected',
                'message'   => "Loan of {$itemName} was rejected by {$rejector}.",
                'loan_id'   => $loan->loan_id,
            ]);

            DB::commit();
        } catch (\Throwable $e) {
            if (DB::transactionLevel() > 0) {
                DB::rollBack();
            }

            Log::error('Loan rejection transaction failed', [
                'approval_id' => $id,
                'error'       => $e->getMessage(),
            ]);

            return response()->json(['message' => 'An error occurred while rejecting the loan.'], 500);
        }

        $borrower = User::where('id_number', $loan->borrower_id)->first();
        if ($borrower?->email) {
            try {
                $tahap = match (auth()->user()?->role) {
                    'pic' => 'PIC', 'admin' => 'Admin', 'lecturer' => 'Responsible Party', default => 'System'
                };
                Mail::to($borrower->email)->send(new PersetujuanDitolakMail(
                    namaPeminjam: $borrower->name,
                    itemName:     $itemName,
                    penolaName:   $rejector,
                    tahap:        $tahap,
                    link:         rtrim(env('FRONTEND_URL', env('APP_URL')), '/') . '/riwayat',
                ));
            } catch (\Throwable $e) {
                Log::warning('Failed to send rejection email', ['to' => $borrower->email, 'error' => $e->getMessage()]);
            }
        }

        return response()->json(['message' => 'Loan rejected.', 'persetujuan' => new PersetujuanResource($approval)]);
    }

    public function cancelPeminjaman($id)
    {
        $loan = Peminjaman::where('loan_id', $id)->where('borrower_id', request()->user()->id_number)->first();
        if (!$loan) return response()->json(['message' => 'Loan not found.'], 404);

        if ($loan->approval_status !== 'pending') {
            return response()->json(['message' => 'Only pending loans can be cancelled.'], 422);
        }

        $loan->approval_status = 'cancelled';
        $loan->modified_on     = Carbon::now();
        $loan->save();

        Persetujuan::where('loan_id', $id)
            ->where('approval_status', 'pending')
            ->update([
                'approval_status'  => 'cancelled',
                'approval_token'   => null,
                'token_expires_at' => null,
            ]);

        $itemName  = $loan->ruangan?->room_name ?? $loan->alat?->equipment_name ?? 'Item';
        $approvals = Persetujuan::where('loan_id', $id)->get();

        foreach ($approvals as $ap) {
            $targets = [];
            if ($ap->approver_id_number) {
                $targets[] = $ap->approver_id_number;
            } else {
                $targets = User::where('role', 'admin')->pluck('id_number')->toArray();
            }
            foreach (array_unique($targets) as $ni) {
                if ((string) $ni === (string) $loan->borrower_id) continue;
                Notification::create([
                    'id_number' => $ni,
                    'type'      => 'cancelled',
                    'title'     => 'Loan Cancelled',
                    'message'   => "Loan of {$itemName} was cancelled by the borrower.",
                    'loan_id'   => $loan->loan_id,
                ]);
            }
        }

        return response()->json(['message' => 'Loan cancelled successfully.']);
    }
}
