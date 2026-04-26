<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class Task extends Model
{

    use HasFactory;

    /**
     * Champs assignables en masse
     */
    protected $fillable = [
        'title',
        'statut',
    ];

    /**
     * Valeurs par défaut
     */
    protected $attributes = [
        'statut' => 'Non fait',
    ];

}
