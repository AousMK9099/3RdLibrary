<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');
//loginRoutes
Route::post('/register', [\App\Http\Controllers\UserController::class, 'register']);
Route::post('/login', [\App\Http\Controllers\UserController::class, 'login']);
Route::post('/logout', [\App\Http\Controllers\UserController::class, 'logout'])->middleware('auth:sanctum');

//catgoriessRoutess
Route::get('/categories', [\App\Http\Controllers\CategoryController::class, 'index']);
Route::post('/categories', [\App\Http\Controllers\CategoryController::class, 'store']);
Route::put('/categories/{category}', [\App\Http\Controllers\CategoryController::class, 'update']);
Route::delete('/categories/{category}', [\App\Http\Controllers\CategoryController::class, 'destroy']);
Route::get('/categories/{category}/books', [\App\Http\Controllers\CategoryController::class, 'booksByCategory']);

//booksRoutess
Route::get('/books', [\App\Http\Controllers\BookController::class, 'index']);
Route::post('/books', [\App\Http\Controllers\BookController::class, 'store']);
Route::get('/books/{book}', [\App\Http\Controllers\BookController::class, 'show']);
Route::put('/books/{book}', [\App\Http\Controllers\BookController::class, 'update']);
Route::delete('/books/{book}', [\App\Http\Controllers\BookController::class, 'destroy']);
