<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\{Rule, ValidationException};
use App\Models\{Peminjaman, Ruangan, Gedungs, Lantai, User};
use App\Http\Resources\{RuanganResource, JadwaRuanganResource};
use App\Support\MediaUrl;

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

    private function normalizeRoomRequest(Request $request): void
    {
        $map = [
            'kode_ruangan'      => 'room_code',
            'name_ruangan'      => 'room_name',
            'kapasitas'         => 'capacity',
            'fasilitas'         => 'facilities',
            'deskripsi_ruangan' => 'room_description',
            'status_ruangan'    => 'room_status',
            'nomor_lantai'      => 'floor_number',
            'id_gedung'         => 'building_id',
            'id_number_pic'     => 'pic_id_number',
        ];

        $merged = [];
        foreach ($map as $legacy => $canonical) {
            if (!$request->has($canonical) && $request->has($legacy)) {
                $merged[$canonical] = $request->input($legacy);
            }
        }

        $rawStatus = $merged['room_status'] ?? $request->input('room_status');
        if (is_string($rawStatus)) {
            $normalizedStatus = match (strtolower(trim($rawStatus))) {
                'tersedia'       => 'available',
                'tidak_tersedia' => 'unavailable',
                default          => strtolower(trim($rawStatus)),
            };
            $merged['room_status'] = $normalizedStatus;
        }

        if ($merged !== []) {
            $request->merge($merged);
        }
    }

    private function parseFacilities(string $raw): array
    {
        $items = array_values(array_filter(
            array_map('trim', explode(',', $raw)),
            fn (string $item) => $item !== ''
        ));

        if ($items === []) {
            throw ValidationException::withMessages([
                'facilities' => ['Minimal harus ada 1 fasilitas ruangan yang valid.'],
            ]);
        }

        return $items;
    }

    public function store(Request $request)
    {
        if (!$request->user()?->isAdmin()) {
            abort(403, 'Hanya Admin yang diizinkan menambahkan ruangan.');
        }

        $this->normalizeRoomRequest($request);

        $validated = $request->validate([
            'room_code'        => 'required|unique:rooms,room_code',
            'room_name'        => 'required|string|max:255',
            'capacity'         => 'required|integer|min:1',
            'facilities'       => 'required|string',
            'room_description' => 'nullable|string',
            'room_status'      => 'required|in:available,maintenance,unavailable',
            'floor_number'     => 'required|exists:floors,floor_number',
            'building_id'      => 'required|exists:buildings,building_id',
            'pic_id_number'    => [
                'required',
                Rule::exists('users', 'id_number')->whereIn('role', ['lecturer', 'pic']),
            ],
            'foto'             => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
        ], [
            'pic_id_number.exists' => 'PIC yang dipilih harus merupakan dosen atau PIC terdaftar.',
            'foto.image'           => 'File foto ruangan harus berupa gambar.',
            'foto.mimes'           => 'Format foto ruangan harus JPG, JPEG, atau PNG.',
            'foto.max'             => 'Ukuran foto ruangan maksimal 2 MB.',
        ]);

        $facilityItems = $this->parseFacilities($validated['facilities']);
        unset($validated['facilities'], $validated['foto']);

        if ($request->hasFile('foto')) {
            $validated['photo_path'] = $request->file('foto')->store('ruangan', 'public');
        } else {
            $validated['photo_path'] = MediaUrl::ROOM_DEFAULT_PLACEHOLDER;
        }

        $ruangan = DB::transaction(function () use ($validated, $facilityItems) {
            $room = Ruangan::create($validated);
            foreach ($facilityItems as $item) {
                $room->facilities()->create(['facility_name' => $item]);
            }
            return $room;
        });

        $ruangan->load(['building', 'picUser', 'facilities']);

        return response()->json([
            'message' => 'Room added successfully',
            'data'    => new RuanganResource($ruangan),
        ], 201);
    }

    public function update(Request $request, int $id)
    {
        $user = $request->user();
        if (!$user || (!$user->isAdmin() && !$user->isPic())) {
            abort(403, 'Anda tidak memiliki izin mengubah data ruangan.');
        }

        $ruangan = Ruangan::findOrFail($id);
        $this->normalizeRoomRequest($request);

        if ($user->isPic()) {
            $validated = $request->validate([
                'room_description' => 'sometimes|nullable|string',
                'room_status'      => 'sometimes|required|in:available,maintenance',
                'foto'             => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
                'remove_foto'      => 'sometimes|boolean',
            ], [
                'foto.image' => 'File foto ruangan harus berupa gambar.',
                'foto.mimes' => 'Format foto ruangan harus JPG, JPEG, atau PNG.',
                'foto.max'   => 'Ukuran foto ruangan maksimal 2 MB.',
            ]);

            if ($request->hasFile('foto')) {
                MediaUrl::deletePublic($ruangan->photo_path, 'ruangan/');
                $validated['photo_path'] = $request->file('foto')->store('ruangan', 'public');
            } elseif ($request->boolean('remove_foto')) {
                MediaUrl::deletePublic($ruangan->photo_path, 'ruangan/');
                $validated['photo_path'] = MediaUrl::ROOM_DEFAULT_PLACEHOLDER;
            }
            unset($validated['foto'], $validated['remove_foto']);

            $ruangan->update($validated);

            return response()->json([
                'message' => 'Room updated successfully',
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
            'pic_id_number'    => [
                'required',
                Rule::exists('users', 'id_number')->whereIn('role', ['lecturer', 'pic']),
            ],
            'foto'             => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
        ], [
            'pic_id_number.exists' => 'PIC yang dipilih harus merupakan dosen atau PIC terdaftar.',
            'foto.image'           => 'File foto ruangan harus berupa gambar.',
            'foto.mimes'           => 'Format foto ruangan harus JPG, JPEG, atau PNG.',
            'foto.max'             => 'Ukuran foto ruangan maksimal 2 MB.',
        ]);

        $facilityItems = $this->parseFacilities($validated['facilities']);
        unset($validated['facilities'], $validated['foto']);

        if ($request->hasFile('foto')) {
            MediaUrl::deletePublic($ruangan->photo_path, 'ruangan/');
            $validated['photo_path'] = $request->file('foto')->store('ruangan', 'public');
        } elseif ($request->boolean('remove_foto')) {
            MediaUrl::deletePublic($ruangan->photo_path, 'ruangan/');
            $validated['photo_path'] = MediaUrl::ROOM_DEFAULT_PLACEHOLDER;
        }

        DB::transaction(function () use ($ruangan, $validated, $facilityItems) {
            $ruangan->update($validated);
            $ruangan->facilities()->delete();
            foreach ($facilityItems as $item) {
                $ruangan->facilities()->create(['facility_name' => $item]);
            }
        });

        return response()->json([
            'message' => 'Room updated successfully',
            'data'    => new RuanganResource($ruangan->fresh(['building', 'picUser', 'facilities'])),
        ]);
    }

    public function destroy(int $id)
    {
        if (!request()->user()?->isAdmin()) {
            abort(403, 'Hanya Admin yang diizinkan menghapus ruangan.');
        }

        $ruangan = Ruangan::findOrFail($id);
        MediaUrl::deletePublic($ruangan->photo_path, 'ruangan/');
        $ruangan->delete();

        return response()->json(['message' => 'Room deleted successfully']);
    }
}
