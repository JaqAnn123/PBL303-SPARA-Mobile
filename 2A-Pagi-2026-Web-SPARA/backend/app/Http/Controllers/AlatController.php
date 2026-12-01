<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use App\Models\{Alat, Peminjaman};
use App\Http\Resources\{AlatResource, JadwaRuanganResource};

class AlatController extends Controller
{
    public function getAlat()
    {
        $alat = Alat::with('picUser')->get();
        return AlatResource::collection($alat);
    }

    public function show($id)
    {
        $alat = Alat::with('picUser')->findOrFail($id);
        return new AlatResource($alat);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'equipment_code'        => 'required|unique:equipment,equipment_code',
            'equipment_name'        => 'required|string|max:255',
            'equipment_description' => 'nullable|string',
            'equipment_status'      => 'required|in:available,maintenance',
            'pic_id_number'         => 'nullable|exists:users,id_number',
            'foto'                  => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
        ]);

        if ($request->hasFile('foto')) {
            $validated['photo_path'] = $request->file('foto')->store('alat', 'public');
        }
        unset($validated['foto']);

        $alat = Alat::create($validated);

        return response()->json([
            'message' => 'Equipment added successfully',
            'data'    => $alat,
        ], 201);
    }

    public function update(Request $request, $id)
    {
        $alat = Alat::findOrFail($id);

        $validated = $request->validate([
            'equipment_code'        => 'required|unique:equipment,equipment_code,' . $id . ',equipment_id',
            'equipment_name'        => 'required|string|max:255',
            'equipment_description' => 'nullable|string',
            'equipment_status'      => 'required|in:available,maintenance',
            'pic_id_number'         => 'nullable|exists:users,id_number',
            'foto'                  => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
        ]);

        if ($request->hasFile('foto')) {
            if ($alat->photo_path) {
                Storage::disk('public')->delete($alat->photo_path);
            }
            $validated['photo_path'] = $request->file('foto')->store('alat', 'public');
        }
        unset($validated['foto']);

        $alat->update($validated);

        return response()->json([
            'message' => 'Equipment updated successfully',
            'data'    => $alat,
        ]);
    }

    public function jadwalAlat(int $id, string $tanggal)
    {
        $loans = Peminjaman::with('persetujuans')
            ->where('equipment_id', $id)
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

    public function destroy($id)
    {
        $alat = Alat::findOrFail($id);
        $alat->delete();

        return response()->json(['message' => 'Equipment deleted successfully']);
    }
}
