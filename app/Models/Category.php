<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

class Category extends Model
{
    protected $fillablle = ['name'];

    public function books()
    {
        return $this->hasMany(Book::class);
    }
}
