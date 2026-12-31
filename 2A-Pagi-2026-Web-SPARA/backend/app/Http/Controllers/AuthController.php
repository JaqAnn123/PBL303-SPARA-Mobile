<?php

namespace App\Http\Controllers;

use App\Models\{User, Mahasiswa};
use App\Support\MediaUrl;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\{Auth, DB, Hash};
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
        ], [
            'id_number.required' => 'Nomor induk wajib diisi.',
            'id_number.numeric' => 'Nomor induk harus berupa angka.',
            'id_number.digits_between' => 'Nomor induk maksimal 20 digit.',
            'id_number.unique' => 'Nomor induk sudah terdaftar.',
            'name.required' => 'Nama lengkap wajib diisi.',
            'name.max' => 'Nama lengkap maksimal 100 karakter.',
            'email.required' => 'Email wajib diisi.',
            'email.email' => 'Format email tidak valid.',
            'email.max' => 'Email maksimal 100 karakter.',
            'email.unique' => 'Email sudah terdaftar.',
            'phone_number.required' => 'Nomor telepon wajib diisi.',
            'phone_number.max' => 'Nomor telepon maksimal 15 karakter.',
            'study_program_id.required' => 'Program studi wajib dipilih.',
            'study_program_id.exists' => 'Program studi yang dipilih tidak valid.',
            'password.required' => 'Kata sandi wajib diisi.',
            'password.min' => 'Kata sandi minimal 8 karakter.',
            'password.confirmed' => 'Konfirmasi kata sandi tidak sama.',
        ]);

        DB::transaction(function () use ($validated) {
            $user = User::create([
                'id_number' => $validated['id_number'],
                'name' => $validated['name'],
                'email' => $validated['email'],
                'phone_number' => $validated['phone_number'],
                'password'     => Hash::make($validated['password']),
                'role'         => 'student',
            ]);
            
            Mahasiswa::create([
                'id_number' => $user->id_number,
                'study_program_id' => $validated['study_program_id'],
                'status'           => 'active',
            ]);
        });

        return response()->json(['message' => 'Register successful'], 201);
    }

    public function login(Request $request)
    {
        $validated = $request->validate([
            'id_number' => 'required',
            'password' => 'required',
        ], [
            'id_number.required' => 'Nomor induk wajib diisi.',
            'password.required' => 'Kata sandi wajib diisi.',
        ]);

        $userExists = User::where('id_number', $validated['id_number'])->exists();
        if (!$userExists) {
            $this->recordLoginAudit($request, 'FAILURE');
            return response()->json([
                'message' => 'Pengguna tidak ditemukan. Periksa kembali Nomor Induk Anda.',
                'errors' => [
                    'id_number' => ['Pengguna tidak ditemukan. Periksa kembali Nomor Induk Anda.'],
                ],
            ], 401);
        }

        $credentials = [
            'id_number' => $validated['id_number'],
            'password' => $validated['password'],
        ];

        if (!$token = auth()->attempt($credentials)) {
            $failedUser = User::where('id_number', $validated['id_number'])->first();
            $this->recordLoginAudit($request, 'FAILURE', $failedUser);
            return response()->json([
                'message' => 'Kata sandi salah. Silakan coba lagi.',
                'errors' => [
                    'password' => ['Kata sandi salah. Silakan coba lagi.'],
                ],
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
            'message'      => 'Login successful',
            'user'         => $user,
            'access_token' => $token,
            'token_type'   => 'bearer',
            'expires_in'   => auth()->factory()->getTTL() * 60,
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
        $user = $this->formatProfilePhoto(auth()->user(), $request);
        return response()->json(['user' => $user], 200);
    }

    public function logout()
    {
        auth()->logout();
        return response()->json(['message' => 'Logout successful'], 200);
    }

    public function test()
    {
        return response()->json(['test' => 'success'], 200);
    }

    public function updateProfilePhoto(Request $request)
    {
        $request->validate([
            'profile_picture' => 'required|image|mimes:jpg,jpeg,png|max:2048',
        ]);

        $user    = auth()->user();
        $oldPath = $user->getRawOriginal('profile_picture') ?: $user->profile_picture;
        MediaUrl::deletePublic($oldPath, 'profile_picture/');

        $path                  = $request->file('profile_picture')->store('profile_picture', 'public');
        $user->profile_picture = $path;
        $user->save();

        return response()->json([
            'message' => 'Profile photo updated',
            'user'    => $this->formatProfilePhoto($user->fresh(), $request),
        ]);
    }

    public function updateProfilePhone(Request $request)
    {
        $request->validate([
            'phone_number' => 'required|numeric|digits_between:10,15',
        ]);

        $user               = auth()->user();
        $user->phone_number = $request->phone_number;
        $user->save();

        return response()->json([
            'message' => 'Phone number updated',
            'user'    => $this->formatProfilePhoto($user),
        ], 200);
    }

    public function updatePassword(Request $request)
    {
        $request->validate([
            'current_password' => 'required',
            'password'         => 'required|confirmed|min:8',
        ]);

        $user = auth()->user();
        if (!Hash::check($request->current_password, $user->password)) {
            return response()->json(['message' => 'Current password is incorrect.'], 422);
        }

        $user->password = Hash::make($request->password);
        $user->save();

        return response()->json(['message' => 'Password updated successfully.'], 200);
    }
}
