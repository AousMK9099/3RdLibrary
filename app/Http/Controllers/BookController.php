<?php

namespace App\Http\Controllers;

use App\Models\Book;
use Illuminate\Http\Request;

class BookController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $books = Book::all();
        return response()->json($books);
    }

    /**
     * Show the form for creating a new resource.
     */
    public function create()
    {

    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'author' => 'required|string|max:255',
            'category_id' => 'integer|required|exists:categories,id',
            'description' => 'required|string',
            'total_quantity' => 'required|integer|min:1',
            'price' => 'required|numeric|min:1',
        ]);
        $book = new Book();
        $book->fill($validated);
        $book->available_quantity = $validated['total_quantity']; //حط قيمة الكتب المتوفرة نفسها الكتب الكلية (لسا ما استعار حدا)
        $book->save();
        return response()->json($book, 201);
    }
    public function search(Request $request)
    {
        $input = $request->input('bookName');
        $books = Book::where('name', 'like', '%' . $input . '%')
            ->orWhere('author', 'like', '%' . $input . '%')
            ->get();
        return response()->json($books);
    }

    public function searchByCategory(Request $request, $categoryId)
    {
        $input = $request->input('bookName');
        $books = Book::where('category_id', $categoryId)
            ->where('name', 'like', '%' . $input . '%')
            ->orWhere('author', 'like', '%' . $input . '%')
            ->get();
        return response()->json($books);
    }

    /**
     * Display the specified resource.
     */
    public function show(Book $book)
    {
        return response()->json($book);
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(Book $book)
    {

    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Book $book)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Book $book)
    {
        $book->delete();
        return response()->json(['message' => 'Book deleted successfully'], 204);
    }
}
