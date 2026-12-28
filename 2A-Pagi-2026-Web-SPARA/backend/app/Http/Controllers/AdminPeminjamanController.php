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
    /**
     * POST /api/booking-admin
     * Admin creates a loan that is immediately approved.
     */
    public function store(Request $request)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Only admin can use this feature.'], 403);
        }

        $validator = Validator::make($request->all(), [
            'activity_name'  => 'required|string|max:255',
            'activity_type'  => 'required|in:academic,non-academic',
            'activity_date'  => 'required|date',
            'start_date'     => 'nullable|date',
            'end_date'       => 'nullable|date|after_or_equal:start_date',
            'start_time'     => 'required|date_format:H:i',
            'end_time'       => 'required|date_format:H:i|after:start_time',
            'notes'          => 'nullable|string',
            'equipment_id'   => 'nullable|exists:equipment,equipment_id',
            'room_id'        => 'nullable|exists:rooms,room_id',
        ]);

        if ($validator->fails()) {
            return response()->json(['message' => 'Validation failed', 'errors' => $validator->errors()], 422);
        }

        if (!$request->equipment_id && !$request->room_id) {
            return response()->json(['message' => 'Select a room or equipment to borrow.'], 422);
        }

        $startDate = $request->start_date ?? $request->activity_date;
        $endDate   = $request->end_date   ?? $request->activity_date;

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

        // Check room conflicts
        if ($request->room_id) {
            foreach ($allDates as $date) {
                $conflict = Peminjaman::where('room_id', $request->room_id)
                    ->whereNotIn('approval_status', ['rejected', 'cancelled'])
                    ->where(function ($q) use ($date) {
                        $q->whereDate('activity_date', $date)
                          ->orWhere(fn ($q2) => $q2->whereDate('start_date', '<=', $date)->whereDate('end_date', '>=', $date));
                    })
                    ->where(fn ($q) => $q->where('start_time', '<', $request->end_time)->where('end_time', '>', $request->start_time))
                    ->exists();
                if ($conflict) {
                    return response()->json(['message' => "Room already booked on {$date} {$request->start_time}–{$request->end_time}."], 409);
                }
            }
        }

        // Check equipment conflicts
        if ($request->equipment_id) {
            foreach ($allDates as $date) {
                $conflict = Peminjaman::where('equipment_id', $request->equipment_id)
                    ->whereNotIn('approval_status', ['rejected', 'cancelled'])
                    ->where(function ($q) use ($date) {
                        $q->whereDate('activity_date', $date)
                          ->orWhere(fn ($q2) => $q2->whereDate('start_date', '<=', $date)->whereDate('end_date', '>=', $date));
                    })
                    ->where(fn ($q) => $q->where('start_time', '<', $request->end_time)->where('end_time', '>', $request->start_time))
                    ->exists();
                if ($conflict) {
                    return response()->json(['message' => "Equipment already borrowed on {$date} {$request->start_time}–{$request->end_time}."], 409);
                }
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
            'approval_status' => 'approved',
            'borrower_id'     => $request->user()->id_number,
            'equipment_id'    => $request->equipment_id,
            'room_id'         => $request->room_id,
            'created_on'      => Carbon::now(),
        ]);

        Persetujuan::create([
            'loan_id'            => $loan->loan_id,
            'approver_id_number' => $request->user()->id_number,
            'approval_status'    => 'approved',
        ]);

        $loan->load(['ruangan', 'alat', 'peminjam', 'persetujuans']);
        app(LoanMailService::class)->sendApproved($loan);

        return response()->json([
            'message'    => 'Loan created and approved directly by admin.',
            'peminjaman' => new PeminjamanResource($loan),
        ], 201);
    }

    /**
     * GET /api/booking-admin
     */
    public function index(Request $request)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Access denied.'], 403);
        }

        $loans = Peminjaman::with(['persetujuans', 'ruangan', 'alat', 'peminjam'])
            ->where('borrower_id', $request->user()->id_number)
            ->orderBy('created_on', 'desc')
            ->get();

        return response()->json([
            'message' => 'Admin loan data retrieved.',
            'data'    => PeminjamanResource::collection($loans),
        ]);
    }
}
