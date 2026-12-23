<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Models\Book;
use Illuminate\Http\Request;



class OrdersController extends Controller
{
    public function index()
    {
        $orders = Order::all();
        return response()->json($orders);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'location' => 'required|string|max:255',
            'items' => 'required|array|min:1',
            'items.*.book_id' => 'required|integer|exists:books,id|distinct',
            'items.*.quantity' => 'required|integer|min:1',
            'items.*.return_date' => 'required|date|after:today',
        ]);

        foreach ($validated['items'] as $item) {
            $book = Book::find($item['book_id']);
            if ($book->available_quantity < $item['quantity']) {
                return response()->json(['message' => 'Not enough copies available for book ID: ' . $book->name], 422);
            }
        }

        $order = Order::create([
            'user_id' => auth()->user()->id(),
            'location' => $request->input('location'),
        ]);

        foreach ($validated['items'] as $item) {
            $order->orderItems()->create([
                'book_id' => $item['book_id'],
                'quantity' => $item['quantity'],
                'return_date' => $item['return_date'],
            ]);
            $book = Book::find($item['book_id']);
            $book->available_quantity -= $item['quantity'];
            $book->save();
        }

        return response()->json($order, 201);
    }

    public function updateStatus(Request $request, $id)
    {
        $request->validate([
            'status' => 'required|in:preparing,sent,received'
        ]);

        $order = Order::findOrFail($id);

        $order->update(['status' => $request->input('status')]);

        return response()->json($order);
    }
    public function updatePaymentStatus(Request $request, $id)
    {
        $request->validate([
            'payment_status' => 'required|in:unpaid,paid'
        ]);


        $order = Order::findOrFail($id);

        $order->update(['payment_status' => $request->input('payment_status')]);
        return response()->json($order);
    }
    public function showStatus($id)
    {
        $order = Order::findOrFail($id);

        return response()->json(['status' => $order->status]);
    }
    public function showPaymentStatus($id)
    {
        $order = Order::findOrFail($id);

        return response()->json(['payment_status' => $order->payment_status]);
    }
    public function showUserRequests($userId)
    {
        $orders = auth()->user()->orders()->get();
        return response()->json($orders);
    }

}
