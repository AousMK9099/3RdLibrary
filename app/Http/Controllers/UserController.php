<?php

namespace App\Http\Controllers;

use Illuminate\Support\Facades\Auth;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use App\Models\User;

class UserController extends Controller
{
    public function register(Request $request)
    {
        $request->validate([
            'username' => ['required', 'string', 'max:255'],
            'phone_number' => ['required', 'string', 'min:8', 'unique:users,phone_number'],
            'password' => ['required', 'string', 'confirmed'],
            'role' => ['required', 'string', 'in:admin,user']
        ]);
        $user = User::create([
            'username' => $request->username,
            'phone_number' => $request->phone_number,
            'password' => Hash::make($request->password),
            'role' => $request->role
        ]);
        return response()->json(['message' => 'User registered successfully', 'user' => $user], 201);


    }

    public function login(Request $request)
    {
        $request->validate([
            'phone_number' => ['required', 'string', 'min:8'],
            'password' => ['required', 'string'],
            'role' => ['required']
        ]);
        if (Auth::attempt($request->only('phone_number', 'password'))) {
            $user = Auth::user();
            $token = $user->createToken('auth_token')->plainTextToken;
            return response()->json(['message' => 'User logged in successfully', 'access_token' => $token]);
        }
        return response()->json(['message' => 'Invalid credentials'], 401);
    }

    public function logout(Request $request)
    {
        Auth::user()->currentAccessToken()->delete();
        return response()->json(['message' => 'User logged out successfully']);
    }


}