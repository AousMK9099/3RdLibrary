<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Category;

class CategoryController extends Controller
{
    public function index()
    {
        $categories = Category::all();
        return response()->json($categories);
    }

    public function store(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255|unique:categories,name'
        ]);
        $category = new Category();
        $category->name = $request->input('name');
        $category->save();

        return response()->json($category, 201);
    }
    public function update(Request $request, $id)
    {
        $category = Category::findOrFail($id);
        $request->validate([
            'name' => 'required|string|max:255|unique:categories,name,' . $category->id
        ]);
        $category->name = $request->input('name');
        $category->save();

        return response()->json($category);
    }
    public function destroy($id)
    {
        $category = Category::findOrFail($id);

        if ($category->books()->exists()) {
            return response()->json([
                'error' => 'Cannot delete category with associated books.'
            ], 409);
        }

        $category->delete();

        return response()->json(['message' => 'Category deleted successfully'], 204);
    }
    public function booksByCategory(Category $category)
    {
        $books = $category->books()->where('available_quantity', '>', 0)->get();

        return response()->json($books);
    }
}
