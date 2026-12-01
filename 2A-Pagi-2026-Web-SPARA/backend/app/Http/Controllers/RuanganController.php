<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\{Storage, DB};
use App\Models\{Peminjaman, Ruangan, Gedungs, Lantai, User};
use App\Http\Resources\{RuanganResource, JadwaRuanganResource};

class RuanganController extends Controller
{
    public function getRuangan()
    {
        $ruangan = Ruangan::with(['building', 'picUser', 'facilities'])->get();
        return RuanganResource::collection($ruangan);
    }

    public function getPicList()
    {
        $pics = DB::table('users')
            ->whereIn('role', ['lecturer', 'pic'])
            ->select('id_number', 'name')
            ->orderBy('name')
            ->get();

        return response()->json(['data' => $pics]);
    }

    public function show(int $id)
    {
        $ruangan = Ruangan::with(['building', 'picUser', 'facilities'])->findOrFail($id);
        return new RuanganResource($ruangan);
    }

    public function jadwalRuangan(int $id, string $tanggal)
    {
        $loans = Peminjaman::with('persetujuans')
            ->where('room_id', $id)
            ->whereNotIn('approval_status', ['rejected', 'cancelled'])
            ->where(function ($q) use ($tanggal) {
                $q->whereDate('activity_date', $tanggal)
                  ->orWhere(function ($q2) use ($tanggal) {
                      $q2->whereDate('start_date', '<=', $tanggal)
                         ->whereDate('end_date', '>=', $tanggal);
                  });
            })
            ->get();

        return JadwaRuanganResource::collection($loans);
    }

    public function getGedung()
    {
        $buildings = Gedungs::all(['building_id', 'building_name']);
        return response()->json(['data' => $buildings]);
    }

    public function getLantai()
    {
        $floors = Lantai::orderBy('floor_number')->get(['id', 'floor_number', 'floor_name']);
        return response()->json(['data' => $floors]);
    }

    public function store(Request $request)
    {
        if ($request->user()?->role === 'pic') {
            abort(403, 'PIC is not allowed to add rooms.');
        }

        $validated = $request->validate([
            'room_code'        => 'required|unique:rooms,room_code',
            'room_name'        => 'required|string|max:255',
            'capacity'         => 'required|integer|min:1',
            'facilities'       => 'required|string',
            'room_description' => 'nullable|string',
            'room_status'      => 'required|in:available,maintenance,unavailable',
            'floor_number'     => 'required|exists:floors,floor_number',
            'building_id'      => 'required|exists:buildings,building_id',
            'pic_id_number'    => 'required|exists:users,id_number',
            'foto'             => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
        ]);

        if ($request->hasFile('foto')) {
            $validated['photo_path'] = $request->file('foto')->store('ruangan', 'public');
        } else {
            $validated['photo_path'] = $validated['photo_path'] ?? 'ruangan/default.jpg';
        }
        unset($validated['foto']);

        $facilitiesRaw = $validated['facilities'];
        unset($validated['facilities']);

        $ruangan = Ruangan::create($validated);

        $items = array_filter(array_map('trim', explode(',', $facilitiesRaw)));
        foreach ($items as $item) {
            $ruangan->facilities()->create(['facility_name' => $item]);
        }

        $ruangan->load(['building', 'picUser', 'facilities']);

        return response()->json([
            'message' => 'Room added successfully',
            'data'    => new RuanganResource($ruangan),
        ], 201);
    }

    public function update(Request $request, int $id)
    {
        $ruangan = Ruangan::findOrFail($id);

        if ($request->user()?->role === 'pic') {
            if (!in_array($request->room_status, ['available', 'maintenance'], true)) {
                abort(403, 'PIC may only set status to available or maintenance.');
            }

            $validated = $request->validate([
                'room_status' => 'required|in:available,maintenance',
            ]);

            $ruangan->update(['room_status' => $validated['room_status']]);

            return response()->json([
                'message' => 'Room status updated',
                'data'    => new RuanganResource($ruangan->fresh(['building', 'picUser', 'facilities'])),
            ]);
        }

        $validated = $request->validate([
            'room_code'        => 'required|unique:rooms,room_code,' . $id . ',room_id',
            'room_name'        => 'required|string|max:255',
            'capacity'         => 'required|integer|min:1',
            'facilities'       => 'required|string',
            'room_description' => 'nullable|string',
            'room_status'      => 'required|in:available,maintenance,unavailable',
            'floor_number'     => 'required|exists:floors,floor_number',
            'building_id'      => 'required|exists:buildings,building_id',
            'pic_id_number'    => 'required|exists:users,id_number',
            'foto'             => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
        ]);

        if ($request->hasFile('foto')) {
            if ($ruangan->photo_path && !str_starts_with($ruangan->photo_path, 'ruangan/default')) {
                Storage::disk('public')->delete($ruangan->photo_path);
            }
            $validated['photo_path'] = $request->file('foto')->store('ruangan', 'public');
        }
        unset($validated['foto']);

        $facilitiesRaw = $validated['facilities'];
        unset($validated['facilities']);

        $ruangan->update($validated);

        $ruangan->facilities()->delete();
        $items = array_filter(array_map('trim', explode(',', $facilitiesRaw)));
        foreach ($items as $item) {
            $ruangan->facilities()->create(['facility_name' => $item]);
        }

        return response()->json([
            'message' => 'Room updated successfully',
            'data'    => new RuanganResource($ruangan->fresh(['building', 'picUser', 'facilities'])),
        ]);
    }

    public function destroy(int $id)
    {
        if (request()->user()?->role === 'pic') {
            abort(403, 'PIC is not allowed to delete rooms.');
        }

        $ruangan = Ruangan::findOrFail($id);
        $ruangan->delete();

        return response()->json(['message' => 'Room deleted successfully']);
    }
}
