<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use App\Models\User;

class AdminController extends Controller
{
    private function checkHead()
    {
        if (!in_array(auth()->user()->role, ['head', 'admin'])) {
            abort(403, 'Access denied');
        }
    }

    public function getAdmin()
    {
        $this->checkHead();
        return response()->json(User::where('role', 'admin')->get());
    }

    public function show($id_number)
    {
        $this->checkHead();
        $admin = User::where('role', 'admin')->where('id_number', $id_number)->firstOrFail();
        return response()->json($admin);
    }

    public function store(Request $request)
    {
        $this->checkHead();

        $validated = $request->validate([
            'id_number'    => 'required|unique:users,id_number',
            'name'         => 'required|string|max:255',
            'email'        => 'required|email|unique:users,email',
            'phone_number' => 'required|string|max:20',
            'password'     => 'required|min:6',
        ]);

        $validated['password'] = Hash::make($validated['password']);
        $validated['role']     = 'admin';

        $admin = User::create($validated);
        return response()->json(['message' => 'Admin added successfully', 'data' => $admin], 201);
    }

    public function update(Request $request, $id_number)
    {
        $this->checkHead();

        $admin = User::where('role', 'admin')->where('id_number', $id_number)->firstOrFail();

        $validated = $request->validate([
            'name'         => 'required|string|max:255',
            'email'        => 'required|email|unique:users,email,' . $id_number . ',id_number',
            'phone_number' => 'required|string|max:20',
        ]);

        $admin->update($validated);
        return response()->json(['message' => 'Admin updated successfully', 'data' => $admin]);
    }

    public function destroy($id_number)
    {
        $this->checkHead();
        $admin = User::where('role', 'admin')->where('id_number', $id_number)->firstOrFail();
        $admin->delete();
        return response()->json(['message' => 'Admin deleted successfully']);
    }
}
