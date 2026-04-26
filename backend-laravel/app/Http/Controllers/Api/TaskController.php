<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Task;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Validation\ValidationException;
use OpenApi\Attributes as OA;

#[OA\Info(
    title: 'TaskFlow API',
    version: '1.0.0',
    description: 'API REST de gestion de tâches — Test de recrutement',
)]
#[OA\Server(
    url: 'http://localhost:8000',
    description: 'Serveur de développement local'
)]
#[OA\Schema(
    schema: 'Task',
    required: ['id', 'title', 'statut'],
    properties: [
        new OA\Property(property: 'id',         type: 'integer', example: 1),
        new OA\Property(property: 'title',       type: 'string',  example: 'Faire les courses'),
        new OA\Property(property: 'statut',      type: 'string',  enum: ['Fait', 'Non fait'], example: 'Non fait'),
        new OA\Property(property: 'created_at',  type: 'string',  format: 'date-time'),
        new OA\Property(property: 'updated_at',  type: 'string',  format: 'date-time'),
    ]
)]
#[OA\Schema(
    schema: 'Error',
    properties: [
        new OA\Property(property: 'success', type: 'boolean', example: false),
        new OA\Property(property: 'message', type: 'string',  example: 'Tâche introuvable (id=99).'),
    ]
)]
class TaskController extends Controller
{
    // ── GET /api/tasks ───────────────────────────────────────────────────
    #[OA\Get(
        path: '/api/tasks',
        summary: 'Lister toutes les tâches',
        tags: ['Tasks'],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Liste retournée avec succès',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'success', type: 'boolean', example: true),
                        new OA\Property(property: 'count',   type: 'integer', example: 3),
                        new OA\Property(
                            property: 'data',
                            type: 'array',
                            items: new OA\Items(ref: '#/components/schemas/Task')
                        ),
                    ]
                )
            ),
        ]
    )]
    public function index(): JsonResponse
    {
        $tasks = Task::orderBy('created_at', 'desc')->get();

        return response()->json([
            'success' => true,
            'data'    => $tasks,
            'count'   => $tasks->count(),
        ]);
    }

    // ── POST /api/tasks ──────────────────────────────────────────────────
    #[OA\Post(
        path: '/api/tasks',
        summary: 'Créer une nouvelle tâche',
        tags: ['Tasks'],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                required: ['title'],
                properties: [
                    new OA\Property(property: 'title', type: 'string', maxLength: 255, example: 'Acheter du pain'),
                ]
            )
        ),
        responses: [
            new OA\Response(
                response: 201,
                description: 'Tâche créée avec succès',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'success', type: 'boolean', example: true),
                        new OA\Property(property: 'message', type: 'string',  example: 'Tâche créée avec succès.'),
                        new OA\Property(property: 'data',    ref: '#/components/schemas/Task'),
                    ]
                )
            ),
            new OA\Response(
                response: 422,
                description: 'Données invalides',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'success', type: 'boolean', example: false),
                        new OA\Property(property: 'message', type: 'string',  example: 'Données invalides.'),
                    ]
                )
            ),
        ]
    )]
    public function store(Request $request): JsonResponse
    {
        try {
            $validated = $request->validate([
                'title' => 'required|string|max:255',
            ]);
        } catch (ValidationException $e) {
            return response()->json([
                'success' => false,
                'message' => 'Données invalides.',
                'errors'  => $e->errors(),
            ], 422);
        }

        $task = Task::create([
            'title'  => $validated['title'],
            'statut' => 'Non fait',
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Tâche créée avec succès.',
            'data'    => $task,
        ], 201);
    }

    // ── PUT /api/tasks/{id} ──────────────────────────────────────────────
    #[OA\Put(
        path: '/api/tasks/{id}',
        summary: "Basculer le statut d'une tâche (Fait ↔ Non fait)",
        tags: ['Tasks'],
        parameters: [
            new OA\Parameter(
                name: 'id',
                in: 'path',
                required: true,
                description: 'Identifiant de la tâche',
                schema: new OA\Schema(type: 'integer', example: 1)
            ),
        ],
        requestBody: new OA\RequestBody(
            required: false,
            content: new OA\JsonContent(
                properties: [
                    new OA\Property(
                        property: 'statut',
                        type: 'string',
                        enum: ['Fait', 'Non fait'],
                        example: 'Fait',
                        description: 'Optionnel : forcer un statut précis. Sans ce champ, le statut est basculé automatiquement.'
                    ),
                ]
            )
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: 'Statut mis à jour',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'success', type: 'boolean', example: true),
                        new OA\Property(property: 'message', type: 'string',  example: 'Statut mis à jour.'),
                        new OA\Property(property: 'data',    ref: '#/components/schemas/Task'),
                    ]
                )
            ),
            new OA\Response(
                response: 404,
                description: 'Tâche introuvable',
                content: new OA\JsonContent(ref: '#/components/schemas/Error')
            ),
        ]
    )]
    public function update(Request $request, int $id): JsonResponse
    {
        $task = Task::find($id);

        if (!$task) {
            return response()->json([
                'success' => false,
                'message' => "Tâche introuvable (id={$id}).",
            ], 404);
        }

        if ($request->has('statut')) {
            $request->validate(['statut' => 'in:Fait,Non fait']);
            $task->statut = $request->statut;
        } else {
            $task->statut = $task->statut === 'Fait' ? 'Non fait' : 'Fait';
        }

        $task->save();

        return response()->json([
            'success' => true,
            'message' => 'Statut mis à jour.',
            'data'    => $task,
        ]);
    }

    // ── DELETE /api/tasks/{id} ───────────────────────────────────────────
    #[OA\Delete(
        path: '/api/tasks/{id}',
        summary: 'Supprimer une tâche',
        tags: ['Tasks'],
        parameters: [
            new OA\Parameter(
                name: 'id',
                in: 'path',
                required: true,
                description: 'Identifiant de la tâche',
                schema: new OA\Schema(type: 'integer', example: 1)
            ),
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Tâche supprimée',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'success', type: 'boolean', example: true),
                        new OA\Property(property: 'message', type: 'string',  example: 'Tâche supprimée.'),
                    ]
                )
            ),
            new OA\Response(
                response: 404,
                description: 'Tâche introuvable',
                content: new OA\JsonContent(ref: '#/components/schemas/Error')
            ),
        ]
    )]
    public function destroy(int $id): JsonResponse
    {
        $task = Task::find($id);

        if (!$task) {
            return response()->json([
                'success' => false,
                'message' => "Tâche introuvable (id={$id}).",
            ], 404);
        }

        $task->delete();

        return response()->json([
            'success' => true,
            'message' => 'Tâche supprimée.',
        ]);
    }
}
