<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Models\Mahasiswa;
use App\Models\User;
use Illuminate\Auth\Events\Registered;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules;
use Inertia\Inertia;
use Inertia\Response;

class RegisteredUserController extends Controller
{
    /**
     * Show the registration page.
     */
    public function create(): Response
    {
        return Inertia::render('auth/register', [
            'studyPrograms' => DB::table('study_programs')
                ->orderBy('study_program_name')
                ->get(['study_program_id', 'study_program_name']),
        ]);
    }

    /**
     * Handle an incoming registration request.
     *
     * @throws \Illuminate\Validation\ValidationException
     */
    public function store(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'id_number' => ['required', 'integer', 'unique:users,id_number'],
            'name' => 'required|string|max:255',
            'phone_number' => ['required', 'string', 'max:15'],
            'study_program_id' => ['required', 'integer', 'exists:study_programs,study_program_id'],
            'email' => 'required|string|lowercase|email|max:255|unique:'.User::class,
            'password' => ['required', 'confirmed', Rules\Password::defaults()],
        ]);

        $user = DB::transaction(function () use ($validated) {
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

            return $user;
        });

        event(new Registered($user));

        Auth::guard('web')->login($user);

        return to_route('dashboard');
    }
}
