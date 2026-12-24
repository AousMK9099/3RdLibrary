<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\OrdersController;
use App\Http\Middleware\AdminMiddleware;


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
Route::delete('/categories/{category}', [\App\Http\Controllers\CategoryController::class, 'destroy'])->middleware(['auth:sanctum', AdminMiddleware::class]);
Route::get('/categories/{category}/books', [\App\Http\Controllers\CategoryController::class, 'booksByCategory']);
Route::post('/categories/{category}/books/search', [\App\Http\Controllers\BookController::class, 'searchByCategory']);

//booksRoutess
Route::get('/books', [\App\Http\Controllers\BookController::class, 'index']);
Route::post('/books', [\App\Http\Controllers\BookController::class, 'store'])->middleware('auth:sanctum', AdminMiddleware::class);
Route::get('/books/{book}', [\App\Http\Controllers\BookController::class, 'show']);
Route::delete('/books/{book}', [\App\Http\Controllers\BookController::class, 'destroy'])->middleware(['auth:sanctum', AdminMiddleware::class]);
Route::post('/books/search', [\App\Http\Controllers\BookController::class, 'search']); //check later


//orderRoutes   
// Admin-only
Route::middleware(['auth:sanctum', AdminMiddleware::class])->group(function () {
    Route::get('/orders', [OrdersController::class, 'index']);

    Route::put('/orders/{id}/status', [OrdersController::class, 'updateStatus']);
    Route::put('/orders/{id}/payment-status', [OrdersController::class, 'updatePaymentStatus']);
});

//users-only
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/orders/{id}/status', [OrdersController::class, 'showStatus']);
    Route::get('/orders/{id}/payment-status', [OrdersController::class, 'showPaymentStatus']);
    Route::get('/my-orders', [OrdersController::class, 'showUserRequests']);
    Route::post('/orders', [OrdersController::class, 'store']);
});