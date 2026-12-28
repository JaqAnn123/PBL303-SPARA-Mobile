<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\{Alat, Peminjaman};
use App\Http\Resources\{AlatResource, JadwaRuanganResource};
use App\Support\MediaUrl;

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

    private function ensureCanManageEquipment(Request $request): void
    {
        $user = $request->user();
        if (!$user || (!$user->isAdmin() && !$user->isPic())) {
            abort(403, 'Hanya Admin atau PIC yang diizinkan mengelola data peralatan.');
        }
    }

    private function ensureAdmin(Request $request): void
    {
        if (!$request->user()?->isAdmin()) {
            abort(403, 'Hanya Admin yang diizinkan menambahkan atau menghapus peralatan.');
        }
    }

    private function normalizeEquipmentRequest(Request $request): void
    {
        $rawStatus = $request->input('equipment_status');
        if (is_string($rawStatus) && strtolower(trim($rawStatus)) === 'tersedia') {
            $request->merge(['equipment_status' => 'available']);
        }
        if ($request->has('pic_id_number') && trim((string) $request->input('pic_id_number')) === '') {
            $request->merge(['pic_id_number' => null]);
        }
    }

    public function store(Request $request)
    {
        $this->ensureAdmin($request);
        $this->normalizeEquipmentRequest($request);

        $validated = $request->validate([
            'equipment_code'        => 'required|unique:equipment,equipment_code',
            'equipment_name'        => 'required|string|max:255',
            'equipment_description' => 'nullable|string',
            'equipment_status'      => 'required|in:available,maintenance',
            'pic_id_number'         => 'nullable|exists:users,id_number',
            'foto'                  => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
        ], [
            'foto.image' => 'File foto alat harus berupa gambar.',
            'foto.mimes' => 'Format foto alat harus JPG, JPEG, atau PNG.',
            'foto.max'   => 'Ukuran foto alat maksimal 2 MB.',
        ]);

        if ($request->hasFile('foto')) {
            $validated['photo_path'] = $request->file('foto')->store('alat', 'public');
        }
        unset($validated['foto']);

        $alat = Alat::create($validated);

        return response()->json([
            'message' => 'Equipment added successfully',
            'data'    => new AlatResource($alat->fresh('picUser')),
        ], 201);
    }

    public function update(Request $request, $id)
    {
        $this->ensureCanManageEquipment($request);
        $this->normalizeEquipmentRequest($request);

        $alat = Alat::findOrFail($id);

        $rules = $request->user()->isPic()
            ? [
                'equipment_description' => 'sometimes|nullable|string',
                'equipment_status'      => 'sometimes|required|in:available,maintenance',
                'foto'                  => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
                'remove_foto'           => 'sometimes|boolean',
            ]
            : [
                'equipment_code'        => 'required|unique:equipment,equipment_code,' . $id . ',equipment_id',
                'equipment_name'        => 'required|string|max:255',
                'equipment_description' => 'nullable|string',
                'equipment_status'      => 'required|in:available,maintenance',
                'pic_id_number'         => 'nullable|exists:users,id_number',
                'foto'                  => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
            ];

        $validated = $request->validate($rules, [
            'foto.image' => 'File foto alat harus berupa gambar.',
            'foto.mimes' => 'Format foto alat harus JPG, JPEG, atau PNG.',
            'foto.max'   => 'Ukuran foto alat maksimal 2 MB.',
        ]);

        if ($request->hasFile('foto')) {
            MediaUrl::deletePublic($alat->photo_path, 'alat/');
            $validated['photo_path'] = $request->file('foto')->store('alat', 'public');
        } elseif ($request->boolean('remove_foto')) {
            MediaUrl::deletePublic($alat->photo_path, 'alat/');
            $validated['photo_path'] = null;
        }
        unset($validated['foto'], $validated['remove_foto']);

        $alat->update($validated);

        return response()->json([
            'message' => 'Equipment updated successfully',
            'data'    => new AlatResource($alat->fresh('picUser')),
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
        $this->ensureAdmin(request());

        $alat = Alat::findOrFail($id);
        MediaUrl::deletePublic($alat->photo_path, 'alat/');
        $alat->delete();

        return response()->json(['message' => 'Equipment deleted successfully']);
    }
}
