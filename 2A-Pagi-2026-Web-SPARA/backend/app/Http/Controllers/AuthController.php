<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Models\Mahasiswa;
use App\Support\MediaUrl;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;
use Tymon\JWTAuth\Exceptions\JWTException;

class AuthController extends Controller
{
    private function recordLoginAudit(Request $request, string $result, ?User $user = null): void
    {
        $attemptedId = $request->input('id_number');

        DB::table('audit_logs')->insert([
            'actor' => $user
                ? (string) $user->id_number
                : (is_scalar($attemptedId) ? (string) $attemptedId : null),
            'actor_type' => $user ? $user->role : 'unknown',
            'event_type' => 'AUTHENTICATION',
            'action' => 'LOGIN',
            'result' => $result,
            'event_time' => now(),
            'route' => $request->path(),
            'method' => $request->method(),
            'status_code' => $result === 'SUCCESS' ? 200 : 401,
            'request_id' => $request->header('X-Request-ID'),
            'ip_address' => $request->ip(),
            'details' => $result === 'SUCCESS' ? 'Login berhasil' : 'Login gagal',
        ]);
    }

    private function formatProfilePhoto($user, ?Request $request = null)
    {
        if ($user) {
            $raw = $user->getRawOriginal('profile_picture') ?: $user->profile_picture;
            $user->profile_picture = MediaUrl::fromPath($raw, $request);
        }

        return $user;
    }

    public function register(Request $request)
    {
        $validated = $request->validate([
            'id_number' => 'required|numeric|digits_between:1,20|unique:users,id_number',
            'name' => 'required|string|max:100',
            'email' => 'required|email|max:100|unique:users,email',
            'phone_number' => 'required|string|max:15',
            'study_program_id' => 'required|integer|exists:study_programs,study_program_id',
            'password' => 'required|confirmed|min:8',
        ]);

        DB::transaction(function () use ($validated) {
            $user = User::create([
                'id_number' => $validated['id_number'],
                'name' => $validated['name'],
                'email' => $validated['email'],
                'phone_number' => $validated['phone_number'],
                'password' => Hash::make($validated['password']),
                'role' => 'student',
            ]);
            
            Mahasiswa::create([
                'id_number' => $user->id_number,
                'study_program_id' => $validated['study_program_id'],
                'status' => 'active',
            ]);
        });

        return response()->json([
            'message' => 'Register berhasil',
        ], 201);
    }

    public function login(Request $request)
    {
        $credentials = [
            'id_number' => $request->id_number,
            'password' => $request->password
        ];

        if (!$token = auth()->attempt($credentials)) {
            $this->recordLoginAudit($request, 'FAILURE');

            return response()->json([
                'message' => 'Login gagal',
               

            ], 401);
        }

        // ambil data user yang login
        $user = auth()->user();
        
        $this->recordLoginAudit($request, 'SUCCESS', $user);
        $user = $this->formatProfilePhoto($user, $request);

        return $this->respondWithToken($token, $user);
    }
    protected function respondWithToken($token, $user)
    {
        return response()->json([
            'message' => 'Login berhasil',
            'user' => $user,
            'access_token' => $token,
            'token_type' => 'bearer',
            'expires_in' => auth()->factory()->getTTL() * 60
        ]);
    }

    public function refresh(Request $request)
    {
        try {
            $token = auth('api')->refresh();
            $guard = auth('api')->setToken($token);
            $user = $guard->user();
        } catch (JWTException $exception) {
            return response()->json([
                'message' => 'Sesi Anda tidak valid atau telah berakhir. Silakan masuk kembali.',
            ], 401);
        }

        if (!$user) {
            return response()->json([
                'message' => 'Sesi Anda tidak valid atau telah berakhir. Silakan masuk kembali.',
            ], 401);
        }

        return $this->respondWithToken(
            $token,
            $this->formatProfilePhoto($user, $request)
        );
    }

    public function me(Request $request)
    {
        $user = auth()->user();
        $user = $this->formatProfilePhoto($user, $request);


        return response()->json([
            'user' => $user
        ],200);
    }
    public function logout()
    {
        auth()->logout();
        return response()->json([
            'message' => 'Logout berhasil'
        ],200);
    }
    public function test(){

        return response()->json([
            'test' => 'berhasil test'
        ],200);
    }
    public function updateProfilePhoto(Request $request)
    {
        $request->validate([
            'profile_picture' => 'required|image|mimes:jpg,jpeg,png|max:2048',
        ], [
            'profile_picture.required' => 'Pilih file foto profil terlebih dahulu.',
            'profile_picture.image'    => 'File foto profil harus berupa gambar.',
            'profile_picture.mimes'    => 'Format foto profil harus JPG, JPEG, atau PNG.',
            'profile_picture.max'      => 'Ukuran foto profil maksimal 2 MB.',
        ]);

        $user = auth()->user();

        // Ambil path asli dari DB
        $oldPath = $user->getRawOriginal('profile_picture') ?: $user->profile_picture;
        MediaUrl::deletePublic($oldPath, 'profile_picture/');

        // simpan foto baru ke folder storage/profile_picture
        $path = $request->file('profile_picture')->store('profile_picture', 'public');

        // update path ke database
        $user->profile_picture = $path;
        $user->save();

        return response()->json([
            'message' => 'Foto profil berhasil diperbarui',
            'user' => $this->formatProfilePhoto($user->fresh(), $request),
        ]);
    }
    public function updateProfilePhone(Request $request)
    {
        // 1. Validasi input
        $request->validate([
            'phone_number' => 'required|numeric|digits_between:10,15',
        ], [
            'phone_number.required' => 'Nomor telepon tidak boleh kosong.',
            'phone_number.numeric' => 'Nomor telepon harus berupa angka.',
            'phone_number.digits_between' => 'Nomor telepon harus di antara 10 sampai 15 digit.',
        ]);

        // Ambil data user 
        $user = auth()->user();

        // 3. Update nomor telepon di database
        $user->phone_number = $request->phone_number;
        $user->save();

        return response()->json([
            'message' => 'Nomor telepon berhasil diperbarui',
            'user' => $this->formatProfilePhoto($user),
        ], 200);
    }

    public function updateProfileEmail(Request $request)
    {
        $user = auth()->user();

        $request->validate([
            'email' => [
                'required',
                'email',
                'max:100',
                Rule::unique('users', 'email')->ignore($user->id_number, 'id_number'),
            ],
        ], [
            'email.required' => 'Email tidak boleh kosong.',
            'email.email' => 'Format email tidak valid.',
            'email.unique' => 'Email sudah digunakan oleh akun lain.',
        ]);

        $user->email = $request->email;
        $user->save();

        return response()->json([
            'message' => 'Email berhasil diperbarui.',
            'user' => $this->formatProfilePhoto($user),
        ], 200);
    }

    public function updatePassword(Request $request)
    {
        $request->validate([
            'current_password' => 'required',
            'password' => 'required|confirmed|min:8',
        ]);

        $user = auth()->user();

        if (!Hash::check($request->current_password, $user->password)) {
            return response()->json([
                'message' => 'Password lama tidak sesuai.'
            ], 422);
        }

        $user->password = Hash::make($request->password);
        $user->save();

        return response()->json([
            'message' => 'Password berhasil diperbarui.'
        ], 200);
    }
}
