<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\TaskController;

/*
|--------------------------------------------------------------------------
| API Routes — To-Do List
|--------------------------------------------------------------------------
| Toutes les routes retournent du JSON.
| CORS est géré par le middleware 'api' (config/cors.php).
*/

Route::prefix('tasks')->group(function () {
    Route::get('/',       [TaskController::class, 'index']);   // GET  /api/tasks
    Route::post('/',      [TaskController::class, 'store']);   // POST /api/tasks
    Route::put('/{id}',   [TaskController::class, 'update']); // PUT  /api/tasks/{id}
    Route::delete('/{id}',[TaskController::class, 'destroy']);// DELETE /api/tasks/{id}
});